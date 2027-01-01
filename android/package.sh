set -e
T=${SDK_ROOT:-.}/android-15
$T/aapt2 link -o base.apk -I ${SDK_ROOT:-.}/android-35/android.jar --manifest AndroidManifest.xml -A assets compiled.zip
python -c 'import zipfile;z=zipfile.ZipFile("base.apk","a");z.write("dex/classes.dex","classes.dex");z.close()'
$T/zipalign -f -p 4 base.apk aligned.apk
umask 077
if [ ! -s ascent.p12 ] || [ ! -s pass ]; then
 echo 'Restore the release keystore and password before signing.' >&2
 exit 1
fi
fingerprint=$(keytool -exportcert -keystore ascent.p12 -storepass:file pass -alias ascent | sha256sum | cut -d' ' -f1)
[ "$fingerprint" = "b21ae6e3df2d3d1303dd7dc66581642670d27e30f2d231a8620bd8583d56ff8d" ] || { echo "Wrong signing identity" >&2; exit 1; }
P=Ascent-local.apk
$T/apksigner sign --ks ascent.p12 --ks-pass file:pass --out "$P" aligned.apk
$T/apksigner verify --verbose "$P" |head
$T/zipalign -c 4 "$P"
$T/aapt dump badging "$P"|head -10
ls -lh "$P"
