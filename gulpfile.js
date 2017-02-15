'use strict';
var gulp = require('gulp'),
    coffee = require('gulp-coffee'),
    uglify = require('gulp-uglify'),
    sourcemaps = require('gulp-sourcemaps'),
    sass = require('gulp-sass'),
    makeAbsolute = require('./gulp-plugins/make-absolute'),
    toEbay = require('./gulp-plugins/to-ebay'),
    removeLeadSpace = require('./gulp-plugins/remove-leadspace'),
    enclose = require('./gulp-plugins/enclose'),
    rename = require('gulp-rename'),
    preprocess = require('gulp-preprocess'),
    sort = require('sort-stream2'),
    gulpif = require('gulp-if'),
    ignore = require('gulp-ignore'),
    print = require('gulp-print'),
    rsync = require('gulp-rsync'),
    argv = require('yargs').argv,
    storeSettings = require('./store_settings.json'),
    path = require('path'),
    child_process = require('child_process'),
    Q = require('q'),
    connect = require('gulp-connect'),
    ccode = argv.ccode,
    convertEncoding = require('fd-gulp-convert-encoding');

process.env.STOREFRONT = storeSettings.STOREFRONT;
process.env.ACCOUNT_NAME = storeSettings.ACCOUNT_NAME;
process.env.FEATURE_IMAGE_PATH = storeSettings.FEATURE_IMAGE_PATH;
process.env.FEATURE_IMAGE_COUNT = storeSettings.FEATURE_IMAGE_COUNT;

var productionDocRoot = storeSettings.BASE_PATH + storeSettings.STORE_CODE  + '-' + argv.ccode + '/';

if (argv.production) {
    process.env.DOC_ROOT = productionDocRoot;
} else {
    process.env.DOC_ROOT = '';
}

var production = argv.production;
var paths = {
    coffee: ['src/js/*.coffee', 'src/js/**/*.coffee'],
    jslib: ['src/js/lib/*.js'],
    js: ['src/js/*.js', 'src/js/**/*.js', '!src/js/lib/*.js'],
    sass: ['src/css/*.scss', 'src/css/**/*.scss', '!src/css/includes/*.scss'],
    images: ['src/img/**/*'],
    partials: ['src/partials/**/*.html'],
    html: ['./*.html'],
    buildDir: 'res',
    uploadsDir: './uploads',
    listingHTMLDir: './listing'
};

if (argv.dest !== undefined) {
    console.log(argv.dest);
    paths.buildDir = path.join(argv.dest, paths.buildDir);
    paths.listingHTMLDir = argv.dest;
}
var countries = ['uk', 'de'];

function handleError(err) {
    console.log(err.toString());
    this.emit('end');
}

gulp.task('connect', function () {
    connect.server({
        livereload: true
    });
});

gulp.task('coffee', function () {
    return gulp.src(paths.coffee)
        .pipe(preprocess())
        .pipe(gulpif((!argv.production), sourcemaps.init()))
        .on('error', handleError)
        .pipe(coffee())
        .on('error', handleError)
        .pipe(uglify())
        .on('error', handleError)
        .pipe(gulpif((!argv.production), sourcemaps.write()))
        .on('error', handleError)
        .pipe(gulp.dest(paths.buildDir + '/' + 'js'))
        .pipe(connect.reload());
});

gulp.task('jslib', function () {
    //copy js libs as is.
    return gulp.src(paths.jslib)
        .pipe(gulp.dest(paths.buildDir + '/' + 'js/lib'))
        .pipe(connect.reload());
});

gulp.task('js', function () {
    return gulp.src(paths.js)
        .pipe(preprocess())
        .pipe(sourcemaps.init())
        .on('error', handleError)
        .pipe(uglify())
        .on('error', handleError)
        .pipe(sourcemaps.write())
        .on('error', handleError)
        .pipe(gulp.dest(paths.buildDir + '/' + 'js'))
        .pipe(connect.reload());
});

gulp.task('sass', function () {
    return gulp.src(paths.sass)
        .pipe(sass())
        .on('error', handleError)
        .pipe(gulp.dest(paths.buildDir + '/' + 'css'))
        .pipe(connect.reload());
});

gulp.task('images', function () {

    return gulp.src(paths.images)
        // make sure L10n versions comes after the main.
        .pipe(sort(function (a, b) { return a.path.length - b.path.length; }))
        .pipe(ignore(function($v){
            var patt = new RegExp('-L10n-(?!' + ccode + ')');
            return patt.test($v.path);
        }))
        .pipe(gulpif(!!ccode, rename(function (path) {
            path.basename = path.basename.replace(new RegExp('-L10n-' + ccode), '');
        })))
        .pipe(gulp.dest(paths.buildDir + '/' + 'img'))
        .pipe(connect.reload());
});


gulp.task('partials', function () {
    return gulp.src(paths.partials)
        .pipe(convertEncoding('utf8'))
        .pipe(sort(function (a, b) {return a.path.length - b.path.length; }))
        .pipe(ignore(function($v){
            var patt = new RegExp('-L10n-(?!' + ccode + ')');
            return patt.test($v.path);
        }))
        .pipe(preprocess())
        .pipe(gulpif(production, makeAbsolute(process.env.DOC_ROOT, ['href', 'src', 'ng-src', 'hover-src'])))
        .on('error', handleError)
        .pipe(gulpif(!!ccode, rename(function (path) {
            path.basename = path.basename.replace(new RegExp('-L10n-' + ccode), '');
        })))
        .on('error', handleError)
        .pipe(gulp.dest(paths.buildDir + '/partials'))
        .pipe(connect.reload());
});

gulp.task('listing', function () {
    return gulp.src(paths.html)
        .pipe(convertEncoding('utf8'))
        .pipe(makeAbsolute(productionDocRoot, ['href', 'src', 'ng-src', 'hover-src']))
        .on('error', handleError)
        .pipe(toEbay(productionDocRoot))
        .on('error', handleError)
        .pipe(enclose('main-parent'))
        .on('error', handleError)
        .pipe(removeLeadSpace())
        .on('error', handleError)
        .pipe(gulp.dest(paths.listingHTMLDir));
});

gulp.task('html', function () {
    return gulp.src(paths.html)
        .pipe(connect.reload());

});
gulp.task('watch', ['default', 'connect'], function () {
    gulp.watch(paths.html, ['html']);
    gulp.watch(paths.partials, ['partials']);
    gulp.watch(paths.jslib, ['jslib']);
    gulp.watch(paths.coffee, ['coffee']);
    gulp.watch(paths.sass, ['sass']);
    gulp.watch(paths.images, ['images']);
});
gulp.task('default', ['coffee', 'jslib', 'sass', 'images', 'partials']);

gulp.task('compile-all', function () {
    var promises = [];
    storeSettings.SUPPORTED_COUNTRIES.forEach(function (ccode) {
        var deferred = Q.defer(),
            args = [
                '--dest', path.join(paths.uploadsDir, 'resources', storeSettings.STORE_CODE + '-' + ccode),
                '--ccode', ccode,
                '--production'
            ],
            cmd = "gulp",
            opts = {stdio: 'inherit'},
            proc;
        if (process.platform === 'win32') {
            args = ['/c', '"' + cmd + '"'].concat(args);
            cmd = 'cmd';
            opts.windowsVerbatimArguments = true;
        }
        proc = child_process.spawn(cmd, args, opts);
        proc.on('close', function (code) {
            if (code === 0) {
                deferred.resolve();
            } else {
                deferred.reject(new Error('Store compilation failed.'));
            }
        });
        promises.push(deferred.promise);
    });
    return Q.all(promises);
});

gulp.task('generate-listing', function () {
    var promises = [];
    storeSettings.SUPPORTED_COUNTRIES.forEach(function (ccode) {
        var deferred = Q.defer(),
            proc = child_process.spawn(
                'gulp',
                [
                    'listing',
                    '--dest', path.join(paths.uploadsDir, 'listing', storeSettings.STORE_CODE + '-' + ccode),
                    '--ccode', ccode,
                    '--production'
                ],
                {stdio: 'inherit'}
            );
        proc.on("close", function (code) {
            if (code === 0) {
                deferred.resolve();
            } else {
                deferred.reject(new Error('Listing HTML compilation failed.'));
            }
        });
        promises.push(deferred.promise);
    });
    return Q.all(promises);
});

gulp.task('upload', function () {
    var syncPath = path.join(paths.uploadsDir, 'resources');
    return gulp.src(path.join(syncPath))
        .pipe(rsync({
            root: syncPath,
            username: storeSettings.SERVER.USERNAME,
            hostname: storeSettings.SERVER.HOSTNAME,
            destination: storeSettings.UPLOAD_ROOT,
            recursive: true
        }));
});