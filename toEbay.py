#!/usr/bin/python
import re
#"config"
remote_root = "//elcellonline.com/item_desc"
prepend = """
<script>
        var remote_root='"""+remote_root+"""';
        var ebayPage = true;
        var loadScript = function(url){
            var _a = "<sc";
            var _b = "ript";
            var _c = " sr";
            var _d = "c=";
            var _e = "'"+url+"'";
            var _f = "><\/script>";
            
            document.write(_a+_b+_c+_d+_e+_f);
        }
</script>
"""

def changesrc(match):
    url=match.group(2)
    if url.startswith("http") or url.startswith("//") or url.startswith("{{"):
        return match.group()
    else:
        new_url = remote_root+"/"+url
    return match.group(1)+new_url+match.group(3)

def replace_remote_js(match):
    new_script = "<script> loadScript('"+match.group(1)+"')</script>"
    return new_script

replace = [
    (r"\<!DOCTYPE HTML\>",""),
    (r"\<!doctype html\>",""),
    (r"\<html\>",""),
    (r"\</html\>",""),
    (r"\<head\>","<div>"),
    (r"\</head\>","</div>"),
    (r"(\<body (.+?)\>)",lambda match: "<div "+match.group(2)+">"),
    (r"\<body\>","<div>"),
    (r"\</body\>","</div>"),
    (r"\<title\>.+?\</title\>",""),
    (r"(\<.+?src=[\"'])(.+?)([\"']>)",changesrc),
    (r"\<.+?src=[\"'](.+?)[\"']></script>",replace_remote_js),
    (r"(\<link.+?href=[\"'])(.+?)([\"']\>)",changesrc),
]
files_to_convert = ["index.html"]
for f in files_to_convert:
    text_content = open(f).read()
    page = text_content
    for item in replace:
        page = re.sub(item[0],item[1], page)

    page = prepend+page
    #print page
    with open("foreBay/"+f, 'w') as new_page:
        new_page.write(page)