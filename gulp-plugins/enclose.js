var through = require('through2');
var gutil = require('gulp-util');
var PluginError = gutil.PluginError;

// consts
const PLUGIN_NAME = 'gulp-enclose-in-div';

// plugin level function (dealing with files)
function enclose(divID) {
    if (!divID) {
        divID = new Buffer('<div>"'); // allocate ahead of time
    }

    var prefixText = new Buffer('<div id="'+divID+'">'); // allocate ahead of time
    var suffxText = new Buffer('</div>');
    // creating a stream through which each file will pass
    var stream = through.obj(function(file, enc, cb) {
        if (file.isStream()) {
            this.emit('error', new PluginError(PLUGIN_NAME, 'Streams are not supported!'));
            return cb();
        }

        if (file.isBuffer()) {
            file.contents = Buffer.concat([prefixText, file.contents, suffxText]);
        }

        // make sure the file goes through the next gulp plugin
        this.push(file);

        // tell the stream engine that we are done with this file
        cb();
    });

    // returning the file stream
    return stream;
};

// exporting the plugin main function
module.exports = enclose;