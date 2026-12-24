Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=KQW2P8NNKPXvSA/7z1poMx2rNorBYFeBmS0INv1INda279zdKU6jhRt4zGHUU08tew94
	 ycMfSMTdA9qC60QHEjD/exlZ0LBXX/iKFllJKNr2mXoD6BvbvaDRoo+mZ9W0EiMan3XSs
	 bu613mOco6pRuL8bjmUirooo4IuKlSxCgtg3QtBBaIMHbmibA389FWLmkXhakbz+TUCZG
	 hhoo5mVqAkIJ5XTN4pu4/MyNv2j2mUYd3juGsZqextzP0zqXOQoHOuG/3T2PftkO4mixG
	 Cbhl43gpTNOkMyI9/GmXkFN0GDgCvg7aUh0lFkKHCdqVy1kaqVB9ywaMQu35cFjuv9Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=a1dGSJ94Sohdp5y8uj+nkEOf1nQ2UiDpvzHbyaBrphY=;
	b=AMXR4UkkrslcwWqX4a4MLQG9vfyDbsuWOwAvGrp9/Oy+BVPZmHJldl5xm4re35LHJ0hq
	 EiP70zJGkdlGT16Up6pRFoupGtvwSYLbHD2q3hY93XGsMjymyLBE1cA1hY1PJOMXzoJj+
	 x2VWauVNTv64aaZwl+Ur1NJY0zOJeAPpzOfCj6KqdAfQ+XtKnMQTEzZyP9l1pK7O47udG
	 7Xj5Q5LlSlISlg0xCTPcgWMFVuCKn/yDHCGZqr5CTeTqf2ZbnxbNPvoMV+HoOurASBecI
	 BFGHHQyy0jQ5iyA2r6v9G3jRaWV2eX4LQpMmPvIRSjWOzp8rxIjJpBf5WQGxKEPuQYg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id C345B606A69C
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id B5A5D1F00AF7;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009htg-0HTA;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 50/85] libtraceevent: Load the last plugin directories without HOME
Date: Thu, 24 Dec 2026 16:30:42 -0500
Message-ID: <20261224213805.2312680-51-rostedt@goodmis.org>
X-Mailer: git-send-email 2.53.0
In-Reply-To: <20261224213805.2312680-1-rostedt@goodmis.org>
References: <20261224213805.2312680-1-rostedt@goodmis.org>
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

From: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>

tep_load_plugins_hook() returns when the HOME environment variable is
not set, before it looks at the directories added with
tep_add_plugin_path() with TEP_PLUGIN_LAST. Plugins in those
directories are not loaded for programs run without HOME (as from some
services), although they do not depend on it.

Skip only the plugin directory in the home directory when HOME is not
set. In the unit test, the hook was not called for the plugin in the
TEP_PLUGIN_LAST directory once HOME was unset.

Fixes: 3557ad6ca40a ("tools lib traceevent: Introduced new traceevent API, for adding new plugins directories.")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-plugin.c | 18 ++++++++----------
 1 file changed, 8 insertions(+), 10 deletions(-)

diff --git a/src/event-plugin.c b/src/event-plugin.c
index 2520686090a5..500dcf902cff 100644
--- a/src/event-plugin.c
+++ b/src/event-plugin.c
@@ -597,17 +597,17 @@ void tep_load_plugins_hook(struct tep_handle *tep, const char *suffix,
 	 * or system defaults.
 	 */
 	home = getenv("HOME");
-	if (!home)
-		return;
+	if (home) {
+		ret = asprintf(&path, "%s/%s", home, LOCAL_PLUGIN_DIR);
+		if (ret < 0) {
+			tep_warning("could not allocate plugin memory\n");
+			return;
+		}
 
-	ret = asprintf(&path, "%s/%s", home, LOCAL_PLUGIN_DIR);
-	if (ret < 0) {
-		tep_warning("could not allocate plugin memory\n");
-		return;
+		load_plugins_dir(tep, suffix, path, load_plugin, data);
+		free(path);
 	}
 
-	load_plugins_dir(tep, suffix, path, load_plugin, data);
-
 	if (tep)
 		dir = tep->plugins_dir;
 	while (dir) {
@@ -616,8 +616,6 @@ void tep_load_plugins_hook(struct tep_handle *tep, const char *suffix,
 					 load_plugin, data);
 		dir = dir->next;
 	}
-
-	free(path);
 }
 
 struct tep_plugin_list*
-- 
2.53.0

