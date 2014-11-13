#!/usr/bin/env python
import os
import re
partials_dir = 'res/partials/'
remote_root = "//elcellonline.com/item_desc"
def changesrc(match):
    url=match.group(2)
    if url.startswith("http") or url.startswith("//") or url.startswith("{{"):
        return match.group()
    else:
        new_url = remote_root+"/"+url
    return match.group(1)+new_url+match.group(3)

partial_info = os.walk('res/partials')
# really ugly but works
partials = ([[a for a in p] for p in partial_info])[0][2]
for partial in partials:
    f = open(partials_dir+partial).read()
    new = re.sub(r"(\<.+?src=[\"'])(.+?)([\"'].*?>)", changesrc, f)
    new = re.sub(r"(\<.+?hover-src=[\"'])(.+?)([\"'].*?>)", changesrc, new)
    new = re.sub(r"(\<.+?ng-src=[\"'])(.+?)([\"'].*?>)", changesrc, new)
    new_file = open(partials_dir+partial, 'w')
    new_file.write(new)