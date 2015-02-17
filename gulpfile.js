var gulp = require('gulp');
var coffee = require('gulp-coffee');
var uglify = require('gulp-uglify');
var sourcemaps = require('gulp-sourcemaps');
var sass = require('gulp-sass');
var makeAbsolute = require('./gulp-plugins/make-absolute');
var toEbay = require('./gulp-plugins/to-ebay');
var removeLeadSpace = require('./gulp-plugins/remove-leadspace');
var enclose = require('./gulp-plugins/enclose');
var rename = require("gulp-rename");
var preprocess = require('gulp-preprocess');
var sort = require("sort-stream2");
var gulpif = require('gulp-if');
var argv = require('yargs').argv;
var setoreSettings = require('./store_settings.json');
var path = require('path');
var spawnSync = require('child_process').spawnSync;
var child_process = require('child_process');
var ccode = argv.ccode;
process.env.STOREFRONT = setoreSettings.storefront;
process.env.ACCOUNT_NAME = setoreSettings.account_name;
if (argv.production){
    process.env.DOC_ROOT = setoreSettings.base_path + setoreSettings.store_code +"-"+argv.ccode+"/";
}else{
    process.env.DOC_ROOT = "";
}



var production = argv.production;
console.log(argv.ccode);
var paths = {
    coffee: ['src/js/*.coffee', 'src/js/**/*.coffee'],
    jslib: ['src/js/lib/*.js'],
    js: ['src/js/*.js', 'src/js/**/*.js','!src/js/lib/*.js'],
    sass: ['src/css/*.scss', 'src/css/**/*.scss', '!src/css/includes/*.scss'],
    images: ['src/img/**/*'],
    partials: ['src/partials/**/*.html'],
    html: ['./*.html'],
    build_dir: 'res'
};

if(typeof argv.dest!='undefined'){
    console.log(argv.dest);
    paths.build_dir = path.join(argv.dest, paths.build_dir);
}
var countries = ["uk", "de"];

function handleError(err) {
    console.log(err.toString());
    this.emit('end');
}

gulp.task('coffee', function() {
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
        .pipe(gulp.dest(paths.build_dir + "/" + 'js'));
});

gulp.task('jslib', function() {
    //copy js libs as is.
    return gulp.src(paths.jslib)
        .pipe(gulp.dest(paths.build_dir + "/" + 'js/lib'));
});

gulp.task('js', function() {
    return gulp.src(paths.js)
        .pipe(preprocess())
        .pipe(sourcemaps.init())
        .on('error', handleError)
        .pipe(uglify())
        .on('error', handleError)
        .pipe(sourcemaps.write())
        .on('error', handleError)
        .pipe(gulp.dest(paths.build_dir + "/" + 'js'));
});

gulp.task('sass', function () {
    return gulp.src(paths.sass)
        .pipe(sass())
        .on('error', handleError)
        .pipe(gulp.dest(paths.build_dir + "/" + 'css'));
});

gulp.task('images', function() {
    return gulp.src(paths.images)
        .pipe(sort(function(a,b){return a.path.length - b.path.length}))
        .pipe(gulpif(!!ccode, rename(function(path){
            path.basename = path.basename.replace(new RegExp('-L10n-'+ccode), '');
        })))
        .pipe(gulp.dest(paths.build_dir + "/" + 'img'));
});

var partials = function(name, src, dependencies){
    dependencies = typeof dependencies !== 'undefined' ? dependencies : [];
    gulp.task(name, dependencies, function() {
        console.log(dependencies);
        return gulp.src(src)
            .pipe(sort(function(a,b){return a.path.length - b.path.length}))
            .pipe(preprocess())
            .pipe(gulpif(production, makeAbsolute(process.env.DOC_ROOT, ["href", "src", "ng-src", "hover-src"])))
            .on('error', handleError)
            .pipe(gulpif(production, makeAbsolute(process.env.DOC_ROOT, ["href", "src", "ng-src", "hover-src"])))
            .pipe(gulpif(!!ccode, rename(function(path){
                path.basename = path.basename.replace(new RegExp('-L10n-'+ccode), '');
                console.log(argv.ccode)
            })))
            .pipe(gulp.dest(paths.build_dir + "/" + 'partials'));
    });
};

partials("partials", paths.partials);//'!**/*L10n*'
partials("partials-uk", paths.partials.concat(['!**/!(*L10n*)'], ["partials"]));


gulp.task('index', function() {
    return gulp.src(paths.html)
        .pipe(makeAbsolute(process.env.DOC_ROOT, ["href", "src", "ng-src", "hover-src"]))
        .on('error', handleError)
        .pipe(toEbay(process.env.DOC_ROOT))
        .on('error', handleError)
        .pipe(enclose("main-parent"))
        .on('error', handleError)
        .pipe(removeLeadSpace())
        .on('error', handleError)
        .pipe(gulp.dest('./foreBayUpload'))

});

gulp.task('watch', ['default'], function() {
    gulp.watch(paths.html, ["index"]);
    gulp.watch(paths.partials, ["partials"]);
    gulp.watch(paths.jslib, ["jslib"]);
    gulp.watch(paths.coffee, ["coffee"]);
    gulp.watch(paths.sass, ["sass"]);
    gulp.watch(paths.images, ["images"]);
});
gulp.task('default', ['coffee','jslib', 'sass','images', 'partials', 'index']);
gulp.task('production', ['coffee','jslib', 'sass','images', 'partials', 'index']);


gulp.task('compile-all', function() {
    var proc;
    proc = child_process.spawn('gulp',['images', '--dest', 'all'], {stdio: 'inherit'});
    conole.log("zzxxzzxxzz");

});