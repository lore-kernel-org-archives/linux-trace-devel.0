Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.12
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798150880;
	b=safXfz3P4YpPsuSZusRvDNA7HDqRYR5zIk4RVnayPcdVfXb58LirmSLDCTfK6Epg45Dd
	 RK5SQo89zqU0z5iuNL0vNpRffufyZflpW3GB/qf+PThplE4mHBGTAgtolKlwjZ76gqBPh
	 vE+qqlaoFjOEq0c0isAVJEr7ulZbTdaUNoJmdHT1zugYQcHt4bkGXoyJdP5G6cNp5fAzE
	 W/QdULOdEKcESaJzsBe4xxHAR1ywl1cuym0YjO8qkHcslsNNfQI2GWQPfGpxiyyjQC5Wk
	 DN6lav/yUhB7urJtd2jxCtHIwqLCeAYx3SokcT7qWPOhEV7cPTk4GLCURPPlobdL1vg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798150880;
	h=DMARC-Filter:Received:Received:Date:From:To:Subject:Message-ID:
	 X-Mailer:MIME-Version:Content-Type:Content-Transfer-Encoding:
	 X-Rspamd-Server:X-Rspamd-Queue-Id:X-Stat-Signature:X-Spam-Status:
	 X-Session-Marker:X-Session-ID:DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=FNTyNVq2eh1gAjLCsmPeM/Ws0W5sAK+4hKJPO1hD24c=;
	b=p86JfevEQYwxGHvhm7zlZ6eFLd+4ivuMQ44DHTHVb2p7NkE/RBL+UjnMEs38TeQiY8wR
	 GOk+5/QENPoE0BlpE8+L/umD8DCDdGhqxEgod/c1qVIo99OP1iLRY8x1cJCsSpu05eocy
	 dt2q0+wHrJ5jc5TNqKtqt1HqFdgN8snOubSCQlU51dwxz/2WVmW/HW3dfzm3Ka/wXjGlA
	 ZKV6ryMtzkChRnJFdbpGVNuRO4egwPcNr22zgWzqpzYD9JbVbJMM0PSakm7Vbv307nY+w
	 CkTqmIeMJ/Er3F4Du2m2R8Yqsc3eHfbDQRacihvnXujqAFDyWnmyznGernHuvsaRybA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=tGgQyETX;
	arc=none smtp.remote-ip=216.40.44.12
Received: from relay.hostedemail.com (smtprelay0012.hostedemail.com [216.40.44.12])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id A3BC2606A31A
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 22:21:19 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org A3BC2606A31A
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key, unprotected) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=tGgQyETX
Received: from omf16.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay03.hostedemail.com (Postfix) with ESMTP id A2F85A0CCA
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 22:21:12 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf16.hostedemail.com (Postfix) with ESMTPA id 5E2A22000E
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 22:21:11 +0000 (UTC)
Date: Thu, 24 Dec 2026 17:21:10 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: Linux Trace Devel <linux-trace-devel@vger.kernel.org>
Subject: [PATCH] libtracefs: Deprecate tracefs_hist_add_name()
Message-ID: <20261224172110.4b34c110@gandalf.local.home>
X-Mailer: Claws Mail 3.20.0git84 (GTK+ 2.24.33; x86_64-pc-linux-gnu)
X-Mailing-List: linux-trace-devel@vger.kernel.org
List-Id: <linux-trace-devel.vger.kernel.org>
List-Post: <mailto:linux-trace-devel@vger.kernel.org>
List-Help: <mailto:linux-trace-devel+help@vger.kernel.org>
List-Subscribe: <mailto:linux-trace-devel+subscribe@vger.kernel.org>
List-Unsubscribe: <mailto:linux-trace-devel+unsubscribe@vger.kernel.org>
List-Owner: <mailto:linux-trace-devel+owner@vger.kernel.org>
Precedence: list
MIME-Version: 1.0
Content-Type: text/plain; charset=US-ASCII
Content-Transfer-Encoding: 7bit
X-Rspamd-Server: rspamout07
X-Rspamd-Queue-Id: 5E2A22000E
X-Stat-Signature: bfha55khniyoityi14sd1g3y7wzww4ya
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX19j7nu4xkmMNzvUbI7i2lJvcEJ9GTT/XAM=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:subject:message-id:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=FNTyNVq2eh1gAjLCsmPeM/Ws0W5sAK+4hKJPO1hD24c=; b=tGgQyETXpZjTC53A7JvpdeTNCORyXOGONBBLYlmxjeoR/pdeW8kZv4HlKMwZ2uP19bdIDarwK59fG+E30LvACr0HfecX5NGAjOd7gXs7obQXZeMuvOs7/nTFkXSBLNbf4wUoQ/JWqcehFtXcd3hfEAFX7XmvHRUuGG7n9ryEl8o=
X-HE-Tag: 1798150871-852303
X-HE-Meta: U2FsdGVkX1+iVPy9+y6B5ROaeVgV4Z5NOGxFf4mOTP+cQjpgKopkEJJ9Xq2Rz8tYVkEv86hcoaEadkxTVijAnPgK3YbTSQyLMQ02eaNqsIkVYNC1fCyGEOkuEmPz+eyLyZsH9xwdCjm7/Y0fQcDQU7xu8luZjaxk25U73sYPrScxGo0k7lrzrTRb+5Rd7SarCOojUfydaf0mTHyR4VoSDnIVBv/0tUEvlfM9kynvtKChQQP4zWG6c4xzswaLnceKKLnIklJI74FyLMMrBKzLqtiqeagn3FpPo/EvC8QoAVUYXkm5Pv5QwG2VKxsvk8+WVQzgbLrBFf7sWG1clNcDwp3tQDB5u7No7Q/kdkc8ylvL9UR4lXL+3CZHa09wOSYA

From: Steven Rostedt <rostedt@goodmis.org>

The kernel is going to remove named histograms. Do not include an
interface that creates them. Have it simply set errno to EOPNOTSUPP and
return -1.

Signed-off-by: Steven Rostedt <rostedt@goodmis.org>
---
 Documentation/libtracefs-filter-pid.txt |  1 -
 Documentation/libtracefs-filter.txt     |  1 -
 Documentation/libtracefs-hist-cont.txt  |  1 -
 Documentation/libtracefs-hist-mod.txt   | 10 +---------
 Documentation/libtracefs-sql.txt        |  1 -
 Documentation/libtracefs-synth-info.txt |  1 -
 Documentation/libtracefs-synth.txt      |  1 -
 Documentation/libtracefs-synth2.txt     |  1 -
 Documentation/libtracefs.txt            |  1 -
 check-manpages.sh                       |  2 +-
 src/tracefs-hist.c                      | 18 +++++-------------
 11 files changed, 7 insertions(+), 31 deletions(-)

diff --git a/Documentation/libtracefs-filter-pid.txt b/Documentation/libtracefs-filter-pid.txt
index fa56b0222df0..fa6c04c1ab6f 100644
--- a/Documentation/libtracefs-filter-pid.txt
+++ b/Documentation/libtracefs-filter-pid.txt
@@ -151,7 +151,6 @@ SEE ALSO
 *tracefs_hist_free*(3),
 *tracefs_hist_add_key*(3),
 *tracefs_hist_add_value*(3),
-*tracefs_hist_add_name*(3),
 *tracefs_hist_start*(3),
 *tracefs_hist_destory*(3),
 *tracefs_hist_add_sort_key*(3),
diff --git a/Documentation/libtracefs-filter.txt b/Documentation/libtracefs-filter.txt
index 12726b95ac3a..6bb570b9b86f 100644
--- a/Documentation/libtracefs-filter.txt
+++ b/Documentation/libtracefs-filter.txt
@@ -313,7 +313,6 @@ SEE ALSO
 *tracefs_hist_free*(3),
 *tracefs_hist_add_key*(3),
 *tracefs_hist_add_value*(3),
-*tracefs_hist_add_name*(3),
 *tracefs_hist_start*(3),
 *tracefs_hist_destory*(3),
 *tracefs_hist_add_sort_key*(3),
diff --git a/Documentation/libtracefs-hist-cont.txt b/Documentation/libtracefs-hist-cont.txt
index 7159e274f0c9..70f0844a5410 100644
--- a/Documentation/libtracefs-hist-cont.txt
+++ b/Documentation/libtracefs-hist-cont.txt
@@ -190,7 +190,6 @@ SEE ALSO
 *tracefs_hist_free*(3),
 *tracefs_hist_add_key*(3),
 *tracefs_hist_add_value*(3),
-*tracefs_hist_add_name*(3),
 *tracefs_hist_start*(3),
 *tracefs_hist_destory*(3),
 *tracefs_hist_add_sort_key*(3),
diff --git a/Documentation/libtracefs-hist-mod.txt b/Documentation/libtracefs-hist-mod.txt
index b308c7e5e586..893ff0b64110 100644
--- a/Documentation/libtracefs-hist-mod.txt
+++ b/Documentation/libtracefs-hist-mod.txt
@@ -4,7 +4,7 @@ libtracefs(3)
 NAME
 ----
 tracefs_hist_add_sort_key, tracefs_hist_set_sort_key, tracefs_hist_sort_key_direction,
-tracefs_hist_add_name, tracefs_hist_append_filter, tracefs_hist_echo_cmd, tracefs_hist_command,
+tracefs_hist_append_filter, tracefs_hist_echo_cmd, tracefs_hist_command,
 tracefs_hist_get_name, tracefs_hist_get_event, tracefs_hist_get_system - Update and describe an event histogram
 
 SYNOPSIS
@@ -22,8 +22,6 @@ int *tracefs_hist_sort_key_direction*(struct tracefs_hist pass:[*]_hist_,
 				    const char pass:[*]_sort_key_,
 				    enum tracefs_hist_sort_direction _dir_);
 
-int *tracefs_hist_add_name*(struct tracefs_hist pass:[*]_hist_, const char pass:[*]_name_);
-
 int *tracefs_hist_append_filter*(struct tracefs_hist pass:[*]_hist_,
 			       enum tracefs_filter _type_,
 			       const char pass:[*]_field_,
@@ -72,12 +70,6 @@ existing sort key of _hist_. The _sort_key_ is the sort key to change, and
 _dir_ can be either TRACEFS_HIST_SORT_ASCENDING or TRACEFS_HIST_SORT_DESCENDING,
 to make the direction of the sort key either ascending or descending respectively.
 
-*tracefs_hist_add_name*() adds a name to a histogram. A histogram may be
-named and if the name matches between more than one event, and they have
-compatible keys, the multiple histograms with the same name will be merged
-into a single histogram (shown by either event's hist file). The _hist_
-is the histogram to name, and the _name_ is the name to give it.
-
 *tracefs_hist_append_filter*() creates a filter or appends to it for the
 histogram  event. Depending on _type_, it will build a string of tokens for
 parenthesis or logic statements, or it may add a comparison of _field_
diff --git a/Documentation/libtracefs-sql.txt b/Documentation/libtracefs-sql.txt
index 806fbe466658..acd4cc99e1e3 100644
--- a/Documentation/libtracefs-sql.txt
+++ b/Documentation/libtracefs-sql.txt
@@ -625,7 +625,6 @@ SEE ALSO
 *tracefs_hist_free*(3),
 *tracefs_hist_add_key*(3),
 *tracefs_hist_add_value*(3),
-*tracefs_hist_add_name*(3),
 *tracefs_hist_start*(3),
 *tracefs_hist_destory*(3),
 *tracefs_hist_add_sort_key*(3),
diff --git a/Documentation/libtracefs-synth-info.txt b/Documentation/libtracefs-synth-info.txt
index 6ee0320b61a5..6d79fa99b454 100644
--- a/Documentation/libtracefs-synth-info.txt
+++ b/Documentation/libtracefs-synth-info.txt
@@ -252,7 +252,6 @@ SEE ALSO
 *tracefs_hist_free*(3),
 *tracefs_hist_add_key*(3),
 *tracefs_hist_add_value*(3),
-*tracefs_hist_add_name*(3),
 *tracefs_hist_start*(3),
 *tracefs_hist_destory*(3),
 *tracefs_hist_add_sort_key*(3),
diff --git a/Documentation/libtracefs-synth.txt b/Documentation/libtracefs-synth.txt
index c57725d5ebaf..2afb70901337 100644
--- a/Documentation/libtracefs-synth.txt
+++ b/Documentation/libtracefs-synth.txt
@@ -322,7 +322,6 @@ SEE ALSO
 *tracefs_hist_free*(3),
 *tracefs_hist_add_key*(3),
 *tracefs_hist_add_value*(3),
-*tracefs_hist_add_name*(3),
 *tracefs_hist_start*(3),
 *tracefs_hist_destory*(3),
 *tracefs_hist_add_sort_key*(3),
diff --git a/Documentation/libtracefs-synth2.txt b/Documentation/libtracefs-synth2.txt
index 77cdd0199a58..519ceaf0d111 100644
--- a/Documentation/libtracefs-synth2.txt
+++ b/Documentation/libtracefs-synth2.txt
@@ -248,7 +248,6 @@ SEE ALSO
 *tracefs_hist_free*(3),
 *tracefs_hist_add_key*(3),
 *tracefs_hist_add_value*(3),
-*tracefs_hist_add_name*(3),
 *tracefs_hist_start*(3),
 *tracefs_hist_destory*(3),
 *tracefs_hist_add_sort_key*(3),
diff --git a/Documentation/libtracefs.txt b/Documentation/libtracefs.txt
index 860e2be7d96a..9bd28c88fc2f 100644
--- a/Documentation/libtracefs.txt
+++ b/Documentation/libtracefs.txt
@@ -315,7 +315,6 @@ Histograms:
 	int *tracefs_hist_sort_key_direction*(struct tracefs_hist pass:[*]_hist_,
 					    const char pass:[*]_sort_key_,
 					    enum tracefs_hist_sort_direction _dir_);
-	int *tracefs_hist_add_name*(struct tracefs_hist pass:[*]_hist_, const char pass:[*]_name_);
 	int *tracefs_hist_append_filter*(struct tracefs_hist pass:[*]_hist_,
 				       enum tracefs_filter _type_,
 				       const char pass:[*]_field_,
diff --git a/check-manpages.sh b/check-manpages.sh
index 776365c53403..29d37261a879 100755
--- a/check-manpages.sh
+++ b/check-manpages.sh
@@ -44,7 +44,7 @@ for man in ${MAIN}-*.txt; do
 	done
 done
 
-DEPRECATED="*tracefs_event_append_filter* *tracefs_event_verify_filter*"
+DEPRECATED="*tracefs_event_append_filter* *tracefs_event_verify_filter* *tracefs_hist_add_name*"
 
 sed -ne 's/^[a-z].*[ \*]\([a-z_][a-z_]*\)(.*/\1/p' -e 's/^\([a-z_][a-z_]*\)(.*/\1/p' ../include/tracefs.h | while read f; do
 	if ! grep -q '\*'${f}'\*' $MAIN_FILE; then
diff --git a/src/tracefs-hist.c b/src/tracefs-hist.c
index d67f8eb46117..54f14f22950c 100644
--- a/src/tracefs-hist.c
+++ b/src/tracefs-hist.c
@@ -13,6 +13,7 @@
 #include <errno.h>
 #include <fcntl.h>
 #include <limits.h>
+#include <errno.h>
 #include <ctype.h>
 #include <sys/time.h>
 #include <sys/types.h>
@@ -493,22 +494,13 @@ int tracefs_hist_add_value(struct tracefs_hist *hist, const char *value)
  * @hist: The histogram to name.
  * @name: The name of the histogram.
  *
- * Adds a name to the histogram. Named histograms will share their
- * data with other events that have the same name as if it was
- * a single histogram.
- *
- * If the histogram already has a name, this will fail.
- *
- * Returns 0 on success, -1 on error.
+ * The kernel no longer supports this. Return -1 and add
+ * errno = EOPNOTSUPP.
  */
 int tracefs_hist_add_name(struct tracefs_hist *hist, const char *name)
 {
-	if (hist->name)
-		return -1;
-
-	hist->name = strdup(name);
-
-	return hist->name ? 0 : -1;
+	errno = EOPNOTSUPP;
+	return -1;
 }
 
 static char **
-- 
2.53.0

