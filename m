Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=62.149.156.166
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798066967;
	b=TAk+VBI+5H8EmDNddHqBHR67N197XRqqM+Zq5zuUML+JLxrD+mlkzQKvXNjKzdt8ZPqf
	 EvVRB6SvoZ9VNAwRoQyTXQjFUdkbZsZ/bKD1mSVNh351uyNCmDsVTuyohYhRmIwfiPOEh
	 GHnkA3nZYhqxTuqkc1YamvzwWzqvhGOcmeeQTMAEx8RY65UevlPipDJ1V854zN8aSP86C
	 nwxu/pluTtMbVKEHCkBGAWlxzqBni70xr7IYUboVGVD4Y+VMaDzRuJhYII0zGwaGk9//1
	 kAVXVZCtDHIW4DfE0tBOFga7YgpbwDdCChEx0f7a9RBNGnhbqxC3EnOoeS8mqlMkbEA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798066967;
	h=DMARC-Filter:Received:DKIM-Signature:From:To:Cc:Subject:Date:
	 Message-ID:X-Mailer:MIME-Version:Content-Transfer-Encoding:
	 X-CMAE-Envelope;
	bh=TxwpjvdLBcVPduAb8g2/hDZQzNAw+I5XYZp38mrVpKE=;
	b=DMr5UC9m/2dUpia4y3i0InPnxjUQIHJ3Afz6sH5RcpZeZwN8bXUR+h9p/RUAX3klpAFw
	 d8IJLdMvB5gEphS/aKP4OgzqdXkgCFe7yEX7jvlDnpuu0tfyysd4L9mU3L2Lp6FaYmFBD
	 g9+gDX2q478UtYbmrit46nWs9XImJZcePX7j+8pKp4PEUa+vjI/Iy/9tAoJ1uBzciBc18
	 5pNAcgiyeNd8l6mUcIEa6QihCutUxUJmEAdL1wuzNiyFU0wLjxhzTMcNn2SNHSiFBw71L
	 UOJ/aajD/L70lkc8w6WuOGiQ9tGHKmsB6KwcmMcyb6apCqXVKtfaD4lHAUuxrPoLHGw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=benettiengineering.com;
	spf=pass smtp.mailfrom=benettiengineering.com;
	dkim=pass header.d=aruba.it header.i=@aruba.it header.a=rsa-sha256 header.s=a1 header.b=nHbP2J57;
	arc=none smtp.remote-ip=62.149.156.166
Received: from smtpcmd14166.aruba.it (smtpcmd14166.aruba.it [62.149.156.166])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 9FF32606A31A
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 23:02:45 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 9FF32606A31A
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=benettiengineering.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=benettiengineering.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (2048-bit key) header.d=aruba.it header.i=@aruba.it header.a=rsa-sha256 header.s=a1 header.b=nHbP2J57
Received: from localhost.localdomain ([87.2.175.133])
	by Aruba SMTP with ESMTPSA
	id gVLwxSjSNFSE1gVLwxPxfX; Thu, 24 Dec 2026 00:02:36 +0100
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/simple; d=aruba.it; s=a1;
	t=1798066956; bh=byM1Kz41fsbXDOMia2TLijz5xvAJkuFPh81jkJzHgPQ=;
	h=From:To:Subject:Date:MIME-Version;
	b=nHbP2J57hkVYLllckBKbgbZKW5GKQwBQQyULyZLY3bazsjJb329FTv4dTnCy1eVPv
	 rMpJSU1UgAoO7/VpBOTWG2MWhymbmBlmg4tJp+3tByy1K9J9D3YrNCXvie69uSy09g
	 oJ43yijL2Ti3F4c8KJUgesyRmtGCLLROVClZHKX4DCyAPsd/yaK6/QkU+Q0B2HVMTz
	 blEU5H75WC6VQQLcFZLTpFQFFLIi4jqNDBoB9wNMxZpzWr9XvchCzpzN2nF8qizveI
	 C9iGA5DwELCo30j/T9TBU6M0H03fW01svKAAMA1xFClTLn6OVRg4rKRjBLIXnVwhV7
	 SeIRMdUH97cHg==
From: Giulio Benetti <giulio.benetti@benettiengineering.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>
Subject: [PATCH v5] libtraceevent: Fix build failure due to btf on Linux < 6.0
Date: Thu, 24 Dec 2026 00:02:35 +0100
Message-ID: <20261223230235.1323490-1-giulio.benetti@benettiengineering.com>
X-Mailer: git-send-email 2.47.3
X-Mailing-List: linux-trace-devel@vger.kernel.org
List-Id: <linux-trace-devel.vger.kernel.org>
List-Post: <mailto:linux-trace-devel@vger.kernel.org>
List-Help: <mailto:linux-trace-devel+help@vger.kernel.org>
List-Subscribe: <mailto:linux-trace-devel+subscribe@vger.kernel.org>
List-Unsubscribe: <mailto:linux-trace-devel+unsubscribe@vger.kernel.org>
List-Owner: <mailto:linux-trace-devel+owner@vger.kernel.org>
Precedence: list
MIME-Version: 1.0
Content-Transfer-Encoding: 8bit
X-CMAE-Envelope: MS4xfCNfiIFsYUgb5PinOdSVeRMu9mU39TpbG75TjmbHNvzddGp7l7QuOvvII+F4o0go8sk9N+BhaS4O5MAznRGjSQPiO9zBF+ojxfG3nbgJyZma2J2GoUwD
 wK14IVnakvPL6Fa6Y1J5HoGaWC8e5Heu6FUs+1KKqPW1TZ60RNQtI8yp/95jNsjebyH4LGqoKd8rHKAAxB6BNeECoBRoC7AU7sFv1vWsuSdZN4ba9YGAYbqb
 gjXAXc6C6aiBv4KCCo6Gci+mkTjG7ypUjUGNo2sBbr8=

The enum BTF_KIND_ENUM64 was first introduced by the Linux kernel commit
6089fb325cf7 ("bpf: Add btf enum64 support") in Linux 6.0, so building
trace-btf.c against older kernel headers fails with:

  trace-btf.c:83:10: error: 'BTF_KIND_ENUM64' undeclared here (not in a function)
  trace-btf.c:139:38: error: invalid application of 'sizeof' to incomplete type 'struct btf_enum64'

Check at build time, both in the Makefile and in meson, what linux/btf.h
provides:

- If BTF_KIND_ENUM64 or struct btf_enum64 is missing, define NO_BTF_ENUM64.
  BTF is still supported, except for the ENUM64 kind.

- If linux/btf.h is missing, or is older than Linux 5.17 and so lacks other
  kinds that trace-btf.c needs (BTF_KIND_TYPE_TAG, BTF_KIND_DECL_TAG), define
  NO_BTF. The BTF functions are still part of the library, but
  tep_load_btf() and tep_btf_list_args() return -1, and
  tep_btf_print_args() prints the arguments as raw numbers, as it already
  does when no BTF is loaded.

Move the printing of raw arguments to print_raw_args() to share it between
the two cases, and skip the BTF unit test when built with NO_BTF.

This is based on code by Steven Rostedt.

Link: https://lore.kernel.org/all/20260208172234.3a181553@robin/
Fixes: 87f30d98e3cd ("libtraceevent: Add loading of BTF to the tep handle")
Signed-off-by: Giulio Benetti <giulio.benetti@benettiengineering.com>
---

Notes:
    V1->V2:
    * fixed meson check and all bft C source
    V2->V3:
    * check struct parameters other than only BTF_KIND_ENUM64
    V3->V4:
    * add "libtraceevent:" prefix to subject
    * move #include <linux/btf.h> into the #else branch of #ifdef NO_BTF
    * drop leftover debug code (tee /tmp/t.c and early return -1 in btf_type_size())
    V4->V5 (review: https://lore.kernel.org/linux-trace-devel/20261223113026.7671b625@gandalf.local.home/):
    * add NO_BTF_ENUM64 and only drop ENUM64 support when it is not defined,
      instead of disabling BTF entirely
    * use NO_BTF only when linux/btf.h is missing or older than Linux 5.17
    * keep all the public BTF functions defined when NO_BTF is set
    * use the existing try-cc from scripts/features.mk for the checks in the
      Makefile, instead of adding a test-build macro
    * no longer move the CFLAGS block in the Makefile
    * commit log: refer to the kernel commit by SHA and title, "build time"
      instead of "runtime", credit Steven with a sentence and a Link: instead of
      a Signed-off-by, drop Co-authored-by, add Fixes:
    * start a new thread
    
    BTF support, depending on the linux/btf.h used for the build:
    * Linux >= 6.0: full BTF support, as before
    * Linux 5.17 to 5.19 (NO_BTF_ENUM64): BTF support without the ENUM64 kind
    * older or missing (NO_BTF): no BTF, arguments are printed as raw numbers
    
    What is left:
    * with NO_BTF_ENUM64, tep_load_btf() still rejects BTF that contains ENUM64
      types (as the vmlinux of recent kernels does) with "Invalid type 19"
    * the change to the BTF unit test is only compile-tested
    
    Tests:
    Built with make and meson against the btf.h of Linux 5.4, 5.10, 5.15, 5.16,
    5.17, 5.19, 6.0 and of the build host, and with an unusable btf.h.
    
    Also built 1.9.1 plus this patch with Buildroot:
    * arm, Linux 5.10 headers: fails without the patch, builds with NO_BTF
    * x86_64, Linux 5.19 headers: fails without the patch, builds with
      NO_BTF_ENUM64, and BTF without ENUM64 types is loaded and printed correctly
    libtracefs builds against the library in both cases.

 Makefile                 | 10 ++++++
 src/meson.build          | 18 ++++++++++
 src/trace-btf.c          | 77 +++++++++++++++++++++++++++++++---------
 utest/traceevent-utest.c |  5 +++
 4 files changed, 94 insertions(+), 16 deletions(-)

diff --git a/Makefile b/Makefile
index 8a7a1dd..fe3c8cd 100644
--- a/Makefile
+++ b/Makefile
@@ -130,6 +130,15 @@ else
   CFLAGS := -g -Wall
 endif
 
+# BTF needs a <linux/btf.h> that has at least BTF_KIND_TYPE_TAG (Linux 5.17).
+# BTF_KIND_ENUM64 is newer (Linux 6.0) and is optional.
+BTF_CHECK_FLAGS = $(CPPFLAGS) $(CFLAGS) -c -include linux/btf.h
+ifneq ($(call try-cc,int x = sizeof(struct btf_decl_tag) + BTF_KIND_TYPE_TAG;,$(BTF_CHECK_FLAGS)),y)
+  BTF_FLAGS := -DNO_BTF
+else ifneq ($(call try-cc,int x = sizeof(struct btf_enum64) + BTF_KIND_ENUM64;,$(BTF_CHECK_FLAGS)),y)
+  BTF_FLAGS := -DNO_BTF_ENUM64
+endif
+
 LIBS ?= -ldl
 export LIBS
 
@@ -163,6 +172,7 @@ endif
 override CFLAGS += -fPIC
 override CFLAGS += $(CONFIG_FLAGS) $(INCLUDES) $(PLUGIN_DIR_SQ)
 override CFLAGS += $(udis86-flags) -D_GNU_SOURCE
+override CFLAGS += $(BTF_FLAGS)
 
 # Make sure 32 bit stat() works on large file systems
 override CFLAGS += -D_FILE_OFFSET_BITS=64
diff --git a/src/meson.build b/src/meson.build
index 3a7a082..c66ef89 100644
--- a/src/meson.build
+++ b/src/meson.build
@@ -17,6 +17,24 @@ sources= [
 cc = meson.get_compiler('c')
 dl_dep = cc.find_library('dl')
 
+# BTF needs a <linux/btf.h> that has at least BTF_KIND_TYPE_TAG (Linux 5.17).
+# BTF_KIND_ENUM64 is newer (Linux 6.0) and is optional.
+btf_test_code = '''
+#include <linux/btf.h>
+int x = sizeof(struct btf_decl_tag) + BTF_KIND_TYPE_TAG;
+'''
+
+btf_enum64_test_code = '''
+#include <linux/btf.h>
+int x = sizeof(struct btf_enum64) + BTF_KIND_ENUM64;
+'''
+
+if not cc.compiles(btf_test_code, name : 'BTF support')
+    add_project_arguments('-DNO_BTF', language : 'c')
+elif not cc.compiles(btf_enum64_test_code, name : 'BTF_KIND_ENUM64 support')
+    add_project_arguments('-DNO_BTF_ENUM64', language : 'c')
+endif
+
 libtraceevent = library(
     'traceevent',
     sources,
diff --git a/src/trace-btf.c b/src/trace-btf.c
index 333470c..06eaba4 100644
--- a/src/trace-btf.c
+++ b/src/trace-btf.c
@@ -9,12 +9,34 @@
 #include <stddef.h>
 #include <stdbool.h>
 
-#include <linux/btf.h>
-
 #include "event-parse.h"
 #include "event-utils.h"
 #include "event-parse-local.h"
 
+static void assign_arg(unsigned long long *arg, void *args, int size, int a)
+{
+	*arg = size == 4 ?
+		*(unsigned int *)(args + a * sizeof(int)) :
+		*(unsigned long long *)(args + a * sizeof(long long));
+}
+
+/* Print the arguments as raw numbers, for when there is no BTF info for them */
+static void print_raw_args(struct trace_seq *s, void *args, int nmem, int size)
+{
+	unsigned long long arg;
+
+	for (int i = 0; args && i < nmem; i++) {
+		assign_arg(&arg, args, size, i);
+		trace_seq_printf(s, "%llx", arg);
+		if (i + 1 < nmem)
+			trace_seq_puts(s, ", ");
+	}
+}
+
+#ifndef NO_BTF
+
+#include <linux/btf.h>
+
 struct btf_header;
 struct btf_type;
 
@@ -80,7 +102,9 @@ static const char * const btf_kind_str[NR_BTF_KINDS] = {
 	[BTF_KIND_FLOAT]	= "FLOAT",
 	[BTF_KIND_DECL_TAG]	= "DECL_TAG",
 	[BTF_KIND_TYPE_TAG]	= "TYPE_TAG",
+#ifndef NO_BTF_ENUM64
 	[BTF_KIND_ENUM64]	= "ENUM64",
+#endif
 };
 
 static const char *btf_type_str(const struct btf_type *t)
@@ -135,8 +159,10 @@ static int btf_type_size(struct btf_type *type)
 		return size + sizeof(struct btf_decl_tag);
 	case BTF_KIND_ENUM:
 		return size + sizeof(struct btf_enum) * BTF_INFO_VLEN(type->info);
+#ifndef NO_BTF_ENUM64
 	case BTF_KIND_ENUM64:
 		return size + sizeof(struct btf_enum64) * BTF_INFO_VLEN(type->info);
+#endif
 	case BTF_KIND_STRUCT:
 	case BTF_KIND_UNION:
 		return size + sizeof(struct btf_member) * BTF_INFO_VLEN(type->info);
@@ -426,19 +452,11 @@ static void btf_add_type(struct tep_btf *btf, struct trace_seq *s, int id)
 	}
 }
 
-static void assign_arg(unsigned long long *arg, void *args, int size, int a)
-{
-	*arg = size == 4 ?
-		*(unsigned int *)(args + a * sizeof(int)) :
-		*(unsigned long long *)(args + a * sizeof(long long));
-}
-
 static int init_btf_func(struct tep_btf *btf, struct trace_seq *s,
 			 void *args, int nmem, int size,
 			 const char *func, struct btf_type **p_type)
 {
 	struct btf_type *type = tep_btf_find_func(btf, func);
-	unsigned long long arg;
 	const char *fp;
 
 	if (args && (size != 4 && size != 8))
@@ -456,12 +474,7 @@ static int init_btf_func(struct tep_btf *btf, struct trace_seq *s,
 	}
 
 	if (!type) {
-		for (int i = 0; args && i < nmem; i++) {
-			assign_arg(&arg, args, size, i);
-			trace_seq_printf(s, "%llx", arg);
-			if (i + 1 < nmem)
-				trace_seq_puts(s, ", ");
-		}
+		print_raw_args(s, args, nmem, size);
 		*p_type = NULL;
 		return 0;
 	}
@@ -675,3 +688,35 @@ int tep_btf_print_args(struct tep_handle *tep, struct trace_seq *s, void *args,
 	}
 	return 0;
 }
+
+#else /* NO_BTF */
+
+/* Built without a usable <linux/btf.h>: BTF can never be loaded */
+
+__hidden void btf_free(struct tep_btf *btf)
+{
+}
+
+int tep_load_btf(struct tep_handle *tep, void *raw_data, size_t data_size)
+{
+	tep_warning("libtraceevent was built without BTF support");
+	return -1;
+}
+
+int tep_btf_list_args(struct tep_handle *tep, struct trace_seq *s, const char *func)
+{
+	return -1;
+}
+
+int tep_btf_print_args(struct tep_handle *tep, struct trace_seq *s, void *args,
+		       int nmem, int size, const char *func)
+{
+	if (!func || (args && (size != 4 && size != 8)))
+		return -1;
+
+	/* Same as when there's no BTF loaded */
+	print_raw_args(s, args, nmem, size);
+	return 0;
+}
+
+#endif /* NO_BTF */
diff --git a/utest/traceevent-utest.c b/utest/traceevent-utest.c
index f181ff9..d789a0e 100644
--- a/utest/traceevent-utest.c
+++ b/utest/traceevent-utest.c
@@ -665,6 +665,11 @@ static void test_btf_read(void)
 	int fd, nr = 6;
 	bool malloced = false;
 
+#ifdef NO_BTF
+	printf("[BUILT WITHOUT BTF SUPPORT] ...");
+	return;
+#endif
+
 	fd = open("/sys/kernel/btf/vmlinux", O_RDONLY);
 	if (fd < 0) {
 		printf("[KERNEL DOES NOT HAVE BTF] ...");

base-commit: 3df8e7e6bfb9b5b7670a6f34c30457d6f99a8c16
-- 
2.47.3

