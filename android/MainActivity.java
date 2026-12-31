package pk.ammar.ascent;
import android.app.Activity;
import android.os.*;
import android.content.*;
import android.net.Uri;
import android.webkit.*;
import android.view.*;
import android.graphics.Color;
import android.widget.Toast;
import android.util.Base64;
import java.io.*;
import java.util.concurrent.Executors;
import java.util.concurrent.ExecutorService;
public class MainActivity extends Activity{
 WebView web; ValueCallback<Uri[]> picker;
 static final String ROOT="https://appassets.androidplatform.net/";
 final ExecutorService io=Executors.newSingleThreadExecutor();
 File pending; OutputStream stream;
 public void onCreate(Bundle saved){
  super.onCreate(saved);
  web=new WebView(this);web.setBackgroundColor(Color.rgb(10,16,26));
  android.widget.FrameLayout frame=new android.widget.FrameLayout(this);frame.setBackgroundColor(Color.rgb(10,16,26));frame.addView(web,new android.widget.FrameLayout.LayoutParams(-1,-1));setContentView(frame);
  if(Build.VERSION.SDK_INT>=35)frame.setOnApplyWindowInsetsListener((view,in)->{
   android.graphics.Insets a=in.getInsets(WindowInsets.Type.systemBars()|WindowInsets.Type.displayCutout()|WindowInsets.Type.ime());
   view.setPadding(a.left,a.top,a.right,a.bottom);return WindowInsets.CONSUMED;
  });
  WebSettings w=web.getSettings();w.setJavaScriptEnabled(true);w.setDomStorageEnabled(true);
  w.setAllowFileAccess(false);w.setAllowContentAccess(false);w.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
  w.setSupportZoom(true);w.setBuiltInZoomControls(true);w.setDisplayZoomControls(false);
  web.setWebViewClient(new WebViewClient(){
   public WebResourceResponse shouldInterceptRequest(WebView v,WebResourceRequest r){
    String url=r.getUrl().toString();
    String host=r.getUrl().getHost();if(!r.isForMainFrame()&&"https".equals(r.getUrl().getScheme())&&host!=null&&(host.equals("tfzprpflbaipsqesdkor.supabase.co")||host.equals("api.github.com")))return null;
    if(url.startsWith(ROOT)){
     String f=url.substring(ROOT.length());
     if(f.equals("index.html")||f.matches("d[0-9]+_[0-9]+[.]webp")){
      try{return new WebResourceResponse(f.endsWith("html")?"text/html":"image/webp",f.endsWith("html")?"utf-8":null,getAssets().open(f));}catch(IOException ignored){}
     }
    }
    return new WebResourceResponse("text/plain","utf-8",new ByteArrayInputStream(new byte[0]));
   }
   public boolean shouldOverrideUrlLoading(WebView v,WebResourceRequest r){
    Uri u=r.getUrl();String a=u.getScheme();
    if(r.isForMainFrame()&&("https".equals(a)||"http".equals(a)||"obsidian".equals(a))){
     try{startActivity(new Intent(Intent.ACTION_VIEW,u).addCategory(Intent.CATEGORY_BROWSABLE));}
     catch(Exception e){msg("Install an app that can open this link.");}
    }
    return true;
   }
  });
  web.setWebChromeClient(new WebChromeClient(){
   public boolean onShowFileChooser(WebView v,ValueCallback<Uri[]> cb,FileChooserParams p){
    if(picker!=null)picker.onReceiveValue(null);picker=cb;
    Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*").putExtra(Intent.EXTRA_ALLOW_MULTIPLE,p.getMode()==FileChooserParams.MODE_OPEN_MULTIPLE);
    try{startActivityForResult(i,42);}catch(Exception e){picker=null;cb.onReceiveValue(null);msg("File picker unavailable");}return true;
   }
  });
  web.addJavascriptInterface(new Exporter(),"NativeSave");web.loadUrl(ROOT+"index.html");
 }
 void msg(String text){runOnUiThread(()->Toast.makeText(this,text,Toast.LENGTH_LONG).show());}
 class Exporter{
  @JavascriptInterface public synchronized boolean begin(){
   if(pending!=null)return false;
   try{pending=File.createTempFile("out",".tmp",getCacheDir());stream=new FileOutputStream(pending);return true;}catch(Exception e){clear();return false;}
  }
  @JavascriptInterface public synchronized boolean append(String chunk){
   try{if(stream==null||chunk.length()>300000||pending.length()>105000000)throw new IOException();stream.write(Base64.decode(chunk,Base64.DEFAULT));return true;}catch(Exception e){clear();return false;}
  }
  @JavascriptInterface public synchronized void finish(String name){
   try{stream.close();stream=null;}catch(Exception e){clear();return;}
   String type=name.endsWith(".pdf")?"application/pdf":name.endsWith(".zip")?"application/zip":name.endsWith(".json")?"application/json":"text/plain";
   runOnUiThread(()->{try{startActivityForResult(new Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType(type).putExtra(Intent.EXTRA_TITLE,name.replaceAll("[^a-zA-Z0-9 ._-]","_")),43);}catch(Exception e){clear();msg("Cannot open save dialog");}});
  }
 }
 void clear(){try{if(stream!=null)stream.close();}catch(Exception e){}stream=null;if(pending!=null)pending.delete();pending=null;}
 protected void onActivityResult(int id,int result,Intent data){
  super.onActivityResult(id,result,data);
  if(id==42&&picker!=null){
   java.util.ArrayList<Uri> list=new java.util.ArrayList<>();
   if(result==RESULT_OK&&data!=null){
    ClipData items=data.getClipData();
    if(items!=null){for(int i=0;i<items.getItemCount();i++)list.add(items.getItemAt(i).getUri());}else list.add(data.getData());
   }
   list.removeIf(u->u==null||!"content".equals(u.getScheme()));
   picker.onReceiveValue(list.isEmpty()?null:list.toArray(new Uri[0]));picker=null;
  }
  if(id==43&&pending!=null){
   File file=pending;pending=null;
   if(result!=RESULT_OK||data==null||data.getData()==null){file.delete();return;}
   Uri u=data.getData();
   io.execute(()->{try{
    try(InputStream in=new FileInputStream(file);OutputStream out=getContentResolver().openOutputStream(u,"wt")){
     byte[] buf=new byte[65536];int n;while((n=in.read(buf))!=-1)out.write(buf,0,n);
    }msg("Saved");
   }catch(Exception e){msg("Could not save. Try a different folder.");}finally{file.delete();}});
  }
 }
 public void onBackPressed(){web.evaluateJavascript("androidBack()",a->{if(!"true".equals(a))moveTaskToBack(true);});}
 protected void onDestroy(){web.destroy();io.shutdown();clear();super.onDestroy();}
}
