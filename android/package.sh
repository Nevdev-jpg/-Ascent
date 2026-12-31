set -e
T=${SDK_ROOT:-.}/android-15
$T/aapt2 link -o base.apk -I ${SDK_ROOT:-.}/android-35/android.jar --manifest AndroidManifest.xml -A assets compiled.zip
python -c 'import zipfile;z=zipfile.ZipFile("base.apk","a");z.write("dex/classes.dex","classes.dex");z.close()'
$T/zipalign -f -p 4 base.apk aligned.apk
umask 077
if [ ! -e ascent.p12 ];then
 openssl rand -hex 28 > pass
 keytool -genkeypair -keystore ascent.p12 -storetype PKCS12 -storepass:file pass -alias ascent -keyalg RSA -keysize 3072 -validity 10000 -dname 'CN=Ascent Personal Build'
fi
P=Ascent-local.apk
$T/apksigner sign --ks ascent.p12 --ks-pass file:pass --out "$P" aligned.apk
$T/apksigner verify --verbose "$P" |head
$T/zipalign -c 4 "$P"
$T/aapt dump badging "$P"|head -10
ls -lh "$P"
