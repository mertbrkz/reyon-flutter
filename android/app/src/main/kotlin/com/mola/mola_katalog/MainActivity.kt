package com.mola.mola_katalog

import android.content.Context
import android.net.Uri
import android.graphics.BitmapFactory
import android.widget.FrameLayout
import android.widget.ImageView
import android.view.View
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebView
import android.webkit.WebViewClient
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import java.io.ByteArrayInputStream

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val preferences = getSharedPreferences("kesit", Context.MODE_PRIVATE)
        io.flutter.plugin.common.MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kesit/preferences")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read" -> result.success(preferences.getString("settings", null))
                    "write" -> {
                        preferences.edit().putString("settings", call.arguments as String).apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        flutterEngine.platformViewsController.registry.registerViewFactory("mola/studio", StudioFactory())
    }
}

private class StudioFactory : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView =
        StudioView(context, args as? Map<*, *> ?: emptyMap<String,String>())
}

private class StudioView(context: Context, params: Map<*, *>) : PlatformView {
    private val web = WebView(context)
    private val hostView = FrameLayout(context)
    private val host = "mola-studio.invalid"
    private val allowed = setOf("phone-pro","phone-pink","tablet","laptop","watch","buds","boombox","camera","chair","barn-lamp","sofa","prism","shoe","chrono")
    init {
        val theme = if (params["theme"] == "light") "light" else "dark"
        val id = (params["id"] as? String)?.takeIf { it in allowed } ?: "phone-pro"
        val cover = ImageView(context).apply {
            setBackgroundColor(0xff191d21.toInt())
            scaleType = ImageView.ScaleType.FIT_CENTER
            context.assets.open("flutter_assets/assets/studio/posters/$id.webp").use { setImageBitmap(BitmapFactory.decodeStream(it)) }
            importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
        }
        hostView.addView(web)
        hostView.addView(cover)
        web.setBackgroundColor(0xff191d21.toInt())
        web.settings.apply {
            javaScriptEnabled = true
            allowFileAccess = false
            allowContentAccess = false
        }
        web.webViewClient = object : WebViewClient() {
            override fun onPageCommitVisible(view: WebView, url: String) {
                view.postVisualStateCallback(0L, object : WebView.VisualStateCallback() {
                    override fun onComplete(requestId: Long) { hostView.removeView(cover) }
                })
            }
            override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest) = true
            override fun shouldInterceptRequest(view: WebView, request: WebResourceRequest): WebResourceResponse {
                val uri = request.url
                val name = uri.path.orEmpty().removePrefix("/")
                val missing = { WebResourceResponse("text/plain","utf-8",404,"Not found",emptyMap(),ByteArrayInputStream(ByteArray(0))) }
                if (uri.scheme != "https" || uri.host != host || name.contains("..")) return missing()
                val mime = when(name.substringAfterLast('.')) {
                    "html" -> "text/html"
                    "js" -> "text/javascript"
                    "glb" -> "model/gltf-binary"
                    "hdr" -> "application/octet-stream"
                    "webp" -> "image/webp"
                    else -> return missing()
                }
                return try { WebResourceResponse(mime,if (mime.startsWith("text/")) "utf-8" else null,
                    context.assets.open("flutter_assets/assets/studio/"+name)) } catch (_: java.io.IOException) { missing() }
            }
        }
        web.loadUrl(Uri.Builder().scheme("https").authority(host).path("viewer.html").appendQueryParameter("id",id).appendQueryParameter("theme",theme).build().toString())
    }
    override fun getView(): View = hostView
    override fun dispose() { hostView.removeAllViews(); web.stopLoading(); web.destroy() }
}
