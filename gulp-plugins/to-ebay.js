var through = require('through2');
var gutil = require('gulp-util');
var PluginError = gutil.PluginError;
// consts
const PLUGIN_NAME = 'gulp-to-ebay';
// plugin level function (dealing with files)

var toEbay = function (remote_root) {
    var prepend = '<script>' +
        'var remote_root="'+remote_root+'";'+
        'var ebayPage = true;' +
        'var loadScript = function(url){' +
        'var _a = "<sc";' +
        'var _b = "ript";' +
        'var _c = " sr";' +
        'var _d = "c=";' +
        'var _e = "\'"+url+"\'";' +
        'var _f = "><\\/script>";' +
        'document.write(_a+_b+_c+_d+_e+_f);'+
        '}' +
        '</script>';
    var replace_remote_js = function(match, m1){
        var new_script = "<script> loadScript('"+m1+"')</script>"
        return new_script
    };
    var replace = [
        ["\<!DOCTYPE HTML\>",""],
        ["\<!doctype html\>",""],
        ["\<html\>",""],
        ["\</html\>",""],
        ["\<head\>","<div>"],
        ["\</head\>","</div>"],
        ["(\<body (.+?)\>)", function(match,m1,m2){return "<div "+m2+">";}],
        ["\<body\>","<div>"],
        ["\</body\>","</div>"],
        ["\<title\>.+?\</title\>",""],
        ["\<script.+?src=[\"'](.+?)[\"']></script>",replace_remote_js],
    ];
    // creating a stream through which each file will pass
    var stream = through.obj(function(file, enc, cb) {

        if (file.isStream()) {
            this.emit('error', new PluginError(PLUGIN_NAME, 'Streams are not supported!'));
            return cb();
        }
        if (file.isBuffer()) {
            file.contents = Buffer.concat([new Buffer(prepend), file.contents]);
            var source = file.contents.toString();
            var newStr = source;
            replace.forEach(function(arr){
                newStr = newStr.replace(new RegExp(arr[0], "g"), arr[1]);
            });
            var buff = new Buffer(newStr);
            file.contents = new Buffer(buff);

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
module.exports = toEbay;