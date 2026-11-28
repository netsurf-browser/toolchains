--- xmlwf/xmlwf.c.orig	2026-11-28 18:25:39.839246871 +0000
+++ xmlwf/xmlwf.c	2026-11-28 18:25:49.155317088 +0000
@@ -89,7 +89,7 @@
 
 #include "../lib/xcs.h"
 
-#if defined(_WIN32) && ! defined(O_NOFOLLOW)
+#if ! defined(O_NOFOLLOW)
 #  define O_NOFOLLOW 0
 #endif
 
