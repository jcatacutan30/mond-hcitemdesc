var through = require('through2');
var gutil = require('gulp-util');
var PluginError = gutil.PluginError;
// consts
const PLUGIN_NAME = 'gulp-make-absolute';
// plugin level function (dealing with files)

var makeAbsolute = function (remote_root, tags) {
    if (!tags) {
        var tags = ['src','href'];
    }
    //change relative uri to absolute
    var changesrc = function(match, m1, m2, m3){
        var url = m2;
        if (url.lastIndexOf("http", 0) === 0||url.lastIndexOf("{{", 0) === 0||url.lastIndexOf("//", 0) === 0){
            return m1 + m2 + m3;
        }
        else{
            var new_url = remote_root+"/"+url;
            return m1 + new_url + m3
        }
    };
    // creating a stream through which each file will pass
    var stream = through.obj(function(file, enc, cb) {
        if (file.isStream()) {
            this.emit('error', new PluginError(PLUGIN_NAME, 'Streams are not supported!'));
            return cb();
        }
        if (file.isBuffer()) {
            var source = file.contents.toString();
            //make relative path absolute
            var newStr = source;
            tags.forEach(function(tag){
                newStr = newStr.replace(new RegExp("(\<.+?"+tag+"=[\"'])(.+?)([\"'].*?>)", "g"), changesrc);
            });
            var b = new Buffer(newStr);
            file.contents = new Buffer(b);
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
module.exports = makeAbsolute;