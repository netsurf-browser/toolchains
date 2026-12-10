--- src/lib/ares_set_socket_functions.c.orig	2026-12-10 22:10:12.784690175 +0000
+++ src/lib/ares_set_socket_functions.c	2026-12-10 22:45:17.838888152 +0000
@@ -54,6 +54,9 @@
 #include <fcntl.h>
 #include <limits.h>
 
+#ifdef __riscos
+#include <swis.h>
+#endif
 
 #if defined(__linux__) && defined(TCP_FASTOPEN_CONNECT)
 #  define TFO_SUPPORTED      1
@@ -404,6 +407,34 @@
 static int default_agetsockname(ares_socket_t sock, struct sockaddr *address,
                                 ares_socklen_t *address_len, void *user_data)
 {
+#ifdef __riscos
+  /* It turns out that calling getsockname() on Virtual Acorn's Internet
+   * emulation renders the socket unusable: specifically, select() never
+   * reports that it is readable, resulting in response data never being
+   * seen. Hack around this by pretending all sockets are bound to loopback
+   * in this environment. */
+  static int is_va = -1;
+  if (is_va == -1) {
+    int *code;
+    _kernel_oserror *err = _swix(OS_Module, _INR(0,1)|_OUT(3), 18, "Internet",
+      &code);
+    if (err == NULL && code[5] != 0 &&
+        strstr(((const char *) code) + code[5], "Virtual Acorn") != NULL) {
+      is_va = 1;
+    } else {
+      is_va = 0;
+    }
+  }
+  if (is_va) {
+    struct sockaddr_in sin = {0};
+    sin.sin_family = AF_INET;
+    sin.sin_port = 0;
+    sin.sin_addr.s_addr = INADDR_LOOPBACK;
+    memcpy(address, &sin, *address_len > sizeof(sin) ? sizeof(sin) : *address_len);
+    *address_len = sizeof(struct sockaddr_in);
+    return 0;
+  }
+#endif
   (void)user_data;
   return getsockname(sock, address, address_len);
 }
