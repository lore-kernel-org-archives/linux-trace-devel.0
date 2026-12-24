Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=uHtzubYaMvTMmuV8UqZ6HqOSswrdJ5JJ2ou0egtUQyO3h+nZ+0hzJ0MEPYz/8FukiVHI
	 1O5DQv/2TbyD+eExxG7LuNUYp6CbI89MX0jXx3f0l5Y8MC1ktpT33UaPaB/jrJ32U0Dwv
	 hwE+3k8yUCtreit1IfaD+uWI9CDHUQ/a9Ow+y/83r+2zuKfbA/Fm9D4K5bZCZHxD+Ilb+
	 8/GIzKYjtifoXEHYg5TEnTn/Sa1hAlUwiT8h39XKOFojx9Sk3yuvK0VxB8UF4zMaBWiVZ
	 zWIZ9HGGYsO8QTOsmyYmw/4Q4lvsdadBE+H8w0qsTf9I/JluQh83B4kR0MCwwlpXrWA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=cZKOWgPTnmHfgu8M5HA6YmChBsVuufwA9MMIVNmCEJw=;
	b=nRCcgz2c4TVvNCwC6b52eCMuAAEeHPbojvixznbqRtHtDYUcLoWCbYuBRt3odSRgVAET
	 +XWlEBe75h0D4gzzu6NzpHpJ6vzvvEmQyFKqNexqydJKP3gHBNDT6ahp9LYzoBIWv9gm8
	 ad+B9fixoNQqQB4VCEvfbsYk9iUG5lCGy/TcwuubHm8M0zteZJiETQlAEQXAmxcSCPnI7
	 X6SIoWDUcbd25Cz8SSMjH7F1IMM5xmXwMaVnDZUcUSBR5ZM5x7Nkm3iStCKKG0mxLwK2E
	 pXMigCUI7KUazovgtM3502kDQCrmurFQR8Pw4I+lmQEvnP8AUdeLBzXKbqGDgHNanLw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id EF824606A690
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id E111F1F000DD;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009huA-0wKX;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 56/85] libtraceevent: Name plugin options without an alias by plugin, not file
Date: Thu, 24 Dec 2026 16:30:48 -0500
Message-ID: <20261224213805.2312680-57-rostedt@goodmis.org>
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

A plugin option is named "<plugin>:<option>". With an alias, the plugin
part is the alias, e.g. "ftrace:parent". Without one it is not the same
name everywhere:

 - Options set before the plugin registers them are matched by the name
   the plugin passes to tep_plugin_add_options(), up to its first '.'.

 - tep_plugin_list_options() lists, and tep_plugin_add_option() after
   registration matches, the whole file name that the plugin set in the
   option (op->file; the library does not set it), "plugin_utest.so:uopt2"
   for the unit test's plugin.

So for a plugin that passes its file name to tep_plugin_add_options(),
as the unit test's does, no name works both before and after the plugin
is loaded, and the listed names carry a ".so" that aliased ones do not.

Take the plugin name of an option without an alias from its file name up
to the first '.', as update_option() does with the name it is given, in
tep_plugin_list_options() and in the lookup of registered options. For
such a plugin, that is the name its options are matched by before
registration too. The lookup still accepts the whole file name, so that
callers using the listed names of before keep working. An option with
neither an alias nor a file is listed by its name alone, rather than as
"(null):<option>".

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-plugin.c           | 49 +++++++++++++++++++++++++++++-------
 utest/traceevent-api-utest.c |  9 +++++--
 2 files changed, 47 insertions(+), 11 deletions(-)

diff --git a/src/event-plugin.c b/src/event-plugin.c
index 500dcf902cff..400b6320bb46 100644
--- a/src/event-plugin.c
+++ b/src/event-plugin.c
@@ -91,6 +91,38 @@ static int update_option_value(struct tep_plugin_option *op, const char *val)
 	return 0;
 }
 
+/*
+ * Length of the plugin name in an option's file name: up to the first '.',
+ * as update_option() takes it from the name it is given. So
+ * "plugin_function.so" names the plugin "plugin_function", as an alias
+ * would, without the ".so".
+ */
+static int option_file_len(const char *file)
+{
+	return strcspn(file, ".");
+}
+
+/*
+ * Does @plugin name the plugin of @op: its alias, or, without one, its file
+ * name without the extension? The whole file name, extension included,
+ * still matches, as that was the name before.
+ */
+static bool option_plugin_match(const struct tep_plugin_option *op,
+				const char *plugin)
+{
+	int len;
+
+	if (op->plugin_alias)
+		return strcmp(plugin, op->plugin_alias) == 0;
+	if (!op->file)
+		return false;
+
+	len = option_file_len(op->file);
+	if (strncmp(plugin, op->file, len) == 0 && plugin[len] == '\0')
+		return true;
+	return strcmp(plugin, op->file) == 0;
+}
+
 /**
  * tep_plugin_list_options - get list of plugin options
  *
@@ -113,11 +145,16 @@ char **tep_plugin_list_options(void)
 
 	for (reg = registered_options; reg; reg = reg->next) {
 		for (op = reg->options; op->name; op++) {
-			char *alias = op->plugin_alias ? op->plugin_alias : op->file;
 			char **temp = list;
 			int ret;
 
-			ret = asprintf(&name, "%s:%s", alias, op->name);
+			if (op->plugin_alias)
+				ret = asprintf(&name, "%s:%s", op->plugin_alias, op->name);
+			else if (op->file)
+				ret = asprintf(&name, "%.*s:%s", option_file_len(op->file),
+					       op->file, op->name);
+			else
+				ret = asprintf(&name, "%s", op->name);
 			if (ret < 0)
 				goto err;
 
@@ -275,16 +312,10 @@ find_registered_option(const char *plugin, const char *option)
 {
 	struct registered_plugin_options *reg;
 	struct tep_plugin_option *op;
-	const char *op_plugin;
 
 	for (reg = registered_options; reg; reg = reg->next) {
 		for (op = reg->options; op->name; op++) {
-			if (op->plugin_alias)
-				op_plugin = op->plugin_alias;
-			else
-				op_plugin = op->file;
-
-			if (plugin && strcmp(plugin, op_plugin) != 0)
+			if (plugin && !option_plugin_match(op, plugin))
 				continue;
 			if (strcmp(option, op->name) != 0)
 				continue;
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 7ce240a9d41a..3b17718123f7 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -3257,7 +3257,7 @@ static struct tep_plugin_option utest_options[] = {
 static void test_plugin_options(void)
 {
 	static const char * const names[] = {
-		"utest:uopt1", "plugin_utest.so:uopt2", "utest:uopt3",
+		"utest:uopt1", "plugin_utest:uopt2", "utest:uopt3",
 		"utest:uopt4", "utest:uopt5", "utest:uopt6",
 	};
 	char **list;
@@ -3278,7 +3278,12 @@ static void test_plugin_options(void)
 	CU_TEST(tep_plugin_add_option("utest:uopt1", "late") == 0);
 	CU_TEST(strcmp(utest_options[0].value, "late") == 0);
 	/* Without an alias, by the name tep_plugin_list_options() gives */
-	CU_TEST(tep_plugin_add_option("plugin_utest.so:uopt2", "0") == 0);
+	CU_TEST(tep_plugin_add_option("plugin_utest:uopt2", "0") == 0);
+	CU_TEST(utest_options[1].set == 0);
+	/* and by the whole file name, as before */
+	CU_TEST(tep_plugin_add_option("plugin_utest.so:uopt2", "1") == 0);
+	CU_TEST(utest_options[1].set == 1);
+	CU_TEST(tep_plugin_add_option("plugin_utest:uopt2", "0") == 0);
 	CU_TEST(utest_options[1].set == 0);
 	CU_TEST(tep_plugin_add_option("utest:uopt3", "true") == 0);
 	CU_TEST(utest_options[2].set == 1);
-- 
2.53.0

