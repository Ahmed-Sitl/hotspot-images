# مزامنة إعلانات الهوتسبوت من GitHub إلى الميكروتيك
# مجلد الصفحة على الراوتر: alnooah777920256
# المستودع: https://github.com/Ahmed-Sitl/hotspot-images
#
# بعد رفع الملف للراوتر:
#    /import alnooah777920256/ads/sync-ads.rsc
#
# إن فشل HTTPS مع raw.githubusercontent.com جرّب:
#   https://cdn.jsdelivr.net/gh/Ahmed-Sitl/hotspot-images@main/ads

/system script remove [find name="sync-hotspot-ads"]
/system script add name="sync-hotspot-ads" policy=read,write,policy,test source={
  :local repoUrl "https://raw.githubusercontent.com/Ahmed-Sitl/hotspot-images/main/ads"
  :local dst "alnooah777920256/ads"
  :local keep ",ads.json,ads-list.txt,sync-ads.rsc,"

  /tool fetch url=($repoUrl . "/ads.json") dst-path=($dst . "/ads.json") mode=https check-certificate=no
  :delay 2s
  /tool fetch url=($repoUrl . "/ads-list.txt") dst-path=($dst . "/ads-list.txt") mode=https check-certificate=no
  :delay 2s

  :local listId [/file find name=($dst . "/ads-list.txt")]
  :if ([:len $listId] = 0) do={
    :log warning "sync-hotspot-ads: ads-list.txt not found"
  } else={
    :local content [/file get $listId contents]
    :set keep ($keep . $content . ",")
    :foreach fname in=[:toarray $content] do={
      :while ([:len $fname] > 0 && ([:pick $fname ([:len $fname] - 1)] = "\r" || [:pick $fname ([:len $fname] - 1)] = "\n" || [:pick $fname ([:len $fname] - 1)] = " ")) do={
        :set fname [:pick $fname 0 ([:len $fname] - 1)]
      }
      :if ([:len $fname] > 4 && ([:find $fname ".jpeg"] != nil || [:find $fname ".jpg"] != nil || [:find $fname ".png"] != nil || [:find $fname ".webp"] != nil)) do={
        /tool fetch url=($repoUrl . "/" . $fname) dst-path=($dst . "/" . $fname) mode=https check-certificate=no
        :delay 2s
      }
    }

    :local prefix ($dst . "/")
    :local prefixLen [:len $prefix]
    :foreach i in=[/file find] do={
      :local n [/file get $i name]
      :if ([:len $n] > $prefixLen && [:pick $n 0 $prefixLen] = $prefix) do={
        :local base [:pick $n $prefixLen [:len $n]]
        :if ([:len $base] > 0 && [:find $base "/"] = nil) do={
          :if ([:find $keep ("," . $base . ",")] = nil) do={
            /file remove $i
          }
        }
      }
    }
  }
}

/system scheduler remove [find name="sync-hotspot-ads"]
/system scheduler add name="sync-hotspot-ads" start-time=startup interval=1h on-event=sync-hotspot-ads comment="Download hotspot ads from GitHub"

/system script run sync-hotspot-ads
