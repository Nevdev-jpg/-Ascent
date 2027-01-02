set -e
mkdir -p assets classes dex
cp ../desktop/index.html ../desktop/PDFJS-LICENSE.txt ../desktop/EDITOR-LICENSES.txt assets/
T=${SDK_ROOT:-.}/android-15
J=${SDK_ROOT:-.}/android-35/android.jar
$T/aapt2 compile --dir res -o compiled.zip
java -m jdk.compiler/com.sun.tools.javac.Main -source 8 -target 8 -bootclasspath "$J:$T/core-lambda-stubs.jar" -d classes MainActivity.java
$T/d8 --min-api 26 --lib "$J" --output dex classes/pk/ammar/ascent/*.class
