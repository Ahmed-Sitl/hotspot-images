# مزامنة إعلانات الهوتسبوت من GitHub إلى الميكروتيك
# 1) ارفع مجلد ads إلى GitHub (مستودع عام)
# 2) عدّل AdsRepoUrl أدناه
# 3) من ترمينال الميكروتيك بعد رفع الملف:
#    /import hotspot/ads/sync-ads.rsc
# أو الصق الأوامر هنا بعد تعديل الرابط
#
# مثال raw:
#   https://raw.githubusercontent.com/USER/REPO/main/ads
# مثال jsDelivr (أثبت غالبًا):
#   https://cdn.jsdelivr.net/gh/USER/REPO@main/ads
#
# أنشئ المجلد مرة واحدة برفع أي ملف إلى hotspot/ads
# غيّر USER/REPO في سطر repoUrl داخل السكربت أدناه

/system script remove [find name="sync-hotspot-ads"]
/system script add name="sync-hotspot-ads" policy=read,write,policy,test source={
  :local repoUrl "https://raw.githubusercontent.com/Ahmed-Sitl/hostpot-images/main/ads"
  :local dst "hotspot/ads"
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
      :if ([:len $fname] > 0) do={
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
