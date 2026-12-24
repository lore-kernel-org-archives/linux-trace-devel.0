Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=AFdZ+Ov3oOaVypaJpLw+1tEwIp/EicJ+hGt4FB69cgK5S3aBFLTC5m6tjtLEDrLQN7ip
	 PGp/JwOfQHYsU1vHM3Lfco/RUj8JTWgZ75neMRIB3m/45FmDzGgD7QJjgHyUJrgnAbuUq
	 okJO3FLz5r4ArLSDlgBrazVrfez9XRa/N7bDrQIUN5Xg31/hBm40WGIXLKQMhs7rz2+jq
	 up+NDgQEqO/LlTiefvrApIEpEhqX5ELuzA1UD26b9je4XpIew3+EsYIHO447kimithg5h
	 +mLnXTC4nD1l4PLgIJBORZT4FjF3bpjVewuDYTkl9RME6YTveNZWmUPSg4/xOZaZh4Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=cOkT6MKzWz+V3IsDh4f0tlJQbBPPHmDDy3fgLCQPglY=;
	b=UAOmi2LQuA8SRLOIVfFd6zHukd1tnb7v8mHNZWq6IPCnSkL926l82zpAwTjO1BOOEJew
	 92M5A3TaFmCRRKsi7eHRS0mGEqAsS8pv/xP3FNip38oYt8TYx+a0scZLq2nuXqGhMxIxM
	 CJ7sPXvcaB6KHxd2DozaAjOSqqT67h8fCKrg1wBmZwy1VWHVGJLnvHVebkpJtedDCjjSw
	 RHoy969RrdmBLuDUcv0/DEHjxoPPFKsAb+mDHDXLZYUGFJg38jytHb3qbRlWgBfX/LBXs
	 GfFlzLDefQKqVXi/cZZd+yHjx1PgxWlk0qbcROt/6zQDwLhqndh9ArnMTuHjJBgAucw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id F1321606A6A1
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id C23521F00AE7;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009htm-0OoH;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 51/85] libtraceevent utest: Add tests for plugins and plugin options
Date: Thu, 24 Dec 2026 16:30:43 -0500
Message-ID: <20261224213805.2312680-52-rostedt@goodmis.org>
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

Test tep_add_plugin_path(), tep_load_plugins_hook(), tep_load_plugins(),
tep_unload_plugins(), tep_plugin_add_option() and the plugin functions
that are in the man page synopsis without a description:
tep_plugin_list_options(), tep_plugin_free_options_list(),
tep_plugin_add_options(), tep_plugin_remove_options() and
tep_print_plugins().

- With temporary directories added first and last, set in
  TRACEEVENT_PLUGIN_DIR and under HOME, the hook is called for the
  files with the given suffix, with their directory, in the documented
  order; also without HOME or a tep handle, and not at all when plugins
  are disabled.

- Options set before and after a plugin registers them are applied,
  booleans can be set in any case or toggled, the list of options
  holds "plugin:option" for each, and is empty once they are removed.

- The plugins built with the library (when found next to the utest
  directory) are all loaded and listed; the sched_switch plugin prints
  the captured sched_switch event its own way, with the values decoded
  from the raw data, and the function plugin's options are listed.
  Unloading them brings back the print format output and removes the
  options.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 395 +++++++++++++++++++++++++++++++++++
 1 file changed, 395 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 0ca8b664ad2c..32123b837387 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -4,13 +4,17 @@
  * mostly run against trace data captured from a real kernel (see
  * traceevent-capture.c).
  */
+#include <dirent.h>
 #include <errno.h>
+#include <fcntl.h>
+#include <limits.h>
 #include <stddef.h>
 #include <stdint.h>
 #include <stdio.h>
 #include <stdlib.h>
 #include <string.h>
 #include <unistd.h>
+#include <sys/stat.h>
 
 #include <CUnit/CUnit.h>
 #include <CUnit/Basic.h>
@@ -2991,6 +2995,394 @@ static void test_btf_list_args(void)
 	trace_seq_destroy(&s);
 }
 
+/* Save an environment variable, to put it back with restore_env() */
+static char *save_env(const char *name)
+{
+	char *val = getenv(name);
+
+	return val ? strdup(val) : NULL;
+}
+
+static void restore_env(const char *name, char *val)
+{
+	if (val)
+		setenv(name, val, 1);
+	else
+		unsetenv(name);
+	free(val);
+}
+
+static int make_file(const char *dir, const char *name)
+{
+	char path[PATH_MAX];
+	int fd;
+
+	snprintf(path, sizeof(path), "%s/%s", dir, name);
+	fd = open(path, O_WRONLY | O_CREAT | O_TRUNC, 0644);
+	if (fd < 0)
+		return -1;
+	close(fd);
+	return 0;
+}
+
+static void remove_file(const char *dir, const char *name)
+{
+	char path[PATH_MAX];
+
+	snprintf(path, sizeof(path), "%s/%s", dir, name);
+	unlink(path);
+}
+
+/* The plugin directories made by the test, under one temporary base */
+struct plugin_dirs {
+	char base[64];
+	char first[128];
+	char last[128];
+	char env[128];
+	char home[128];
+	char local[192];	/* $HOME/.local/lib/traceevent/plugins */
+};
+
+static const char * const local_parts[] = {
+	"/.local", "/.local/lib", "/.local/lib/traceevent",
+	"/.local/lib/traceevent/plugins",
+};
+
+static int make_plugin_dirs(struct plugin_dirs *d)
+{
+	char path[PATH_MAX];
+	unsigned int i;
+
+	snprintf(d->base, sizeof(d->base), "/tmp/tep-utest-XXXXXX");
+	if (!mkdtemp(d->base))
+		return -1;
+	snprintf(d->first, sizeof(d->first), "%s/first", d->base);
+	snprintf(d->last, sizeof(d->last), "%s/last", d->base);
+	snprintf(d->env, sizeof(d->env), "%s/env", d->base);
+	snprintf(d->home, sizeof(d->home), "%s/home", d->base);
+	snprintf(d->local, sizeof(d->local), "%s%s", d->home,
+		 local_parts[ARRAY_SIZE(local_parts) - 1]);
+	if (mkdir(d->first, 0755) || mkdir(d->last, 0755) ||
+	    mkdir(d->env, 0755) || mkdir(d->home, 0755))
+		return -1;
+	for (i = 0; i < ARRAY_SIZE(local_parts); i++) {
+		snprintf(path, sizeof(path), "%s%s", d->home, local_parts[i]);
+		if (mkdir(path, 0755))
+			return -1;
+	}
+	/* A plugin and a file that is not one in each */
+	if (make_file(d->first, "first.so") || make_file(d->first, "first.txt") ||
+	    make_file(d->last, "last.so") || make_file(d->last, "o") ||
+	    make_file(d->env, "env.so") || make_file(d->env, "env.so.txt") ||
+	    make_file(d->local, "home.so"))
+		return -1;
+	return 0;
+}
+
+static void remove_plugin_dirs(struct plugin_dirs *d)
+{
+	char path[PATH_MAX];
+	int i;
+
+	remove_file(d->first, "first.so");
+	remove_file(d->first, "first.txt");
+	remove_file(d->last, "last.so");
+	remove_file(d->last, "o");
+	remove_file(d->env, "env.so");
+	remove_file(d->env, "env.so.txt");
+	remove_file(d->local, "home.so");
+	for (i = ARRAY_SIZE(local_parts) - 1; i >= 0; i--) {
+		snprintf(path, sizeof(path), "%s%s", d->home, local_parts[i]);
+		rmdir(path);
+	}
+	rmdir(d->first);
+	rmdir(d->last);
+	rmdir(d->env);
+	rmdir(d->home);
+	rmdir(d->base);
+}
+
+struct hook_data {
+	struct plugin_dirs	*dirs;
+	char			found[256];
+	bool			bad_path;
+};
+
+static void plugin_hook(struct tep_handle *tep, const char *path,
+			const char *name, void *data)
+{
+	struct hook_data *hd = data;
+	const char *expect = NULL;
+
+	if (strcmp(name, "first.so") == 0)
+		expect = hd->dirs->first;
+	else if (strcmp(name, "last.so") == 0)
+		expect = hd->dirs->last;
+	else if (strcmp(name, "env.so") == 0)
+		expect = hd->dirs->env;
+	else if (strcmp(name, "home.so") == 0)
+		expect = hd->dirs->local;
+	/* $HOME/.local/... is given with a trailing '/' */
+	if (!expect || strncmp(path, expect, strlen(expect)) != 0 ||
+	    strspn(path + strlen(expect), "/") != strlen(path + strlen(expect)))
+		hd->bad_path = true;
+	strncat(hd->found, name, sizeof(hd->found) - strlen(hd->found) - 2);
+	strcat(hd->found, " ");
+}
+
+static void test_plugin_hook(void)
+{
+	char *save_home = save_env("HOME");
+	char *save_dir = save_env("TRACEEVENT_PLUGIN_DIR");
+	struct plugin_dirs dirs;
+	struct hook_data hd = { .dirs = &dirs };
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_add_plugin_path(NULL, "/tmp", TEP_PLUGIN_FIRST) == -1);
+	CU_TEST(tep_add_plugin_path(tep, NULL, TEP_PLUGIN_FIRST) == -1);
+
+	if (make_plugin_dirs(&dirs) < 0) {
+		CU_FAIL("Could not make plugin directories");
+		goto out;
+	}
+	setenv("HOME", dirs.home, 1);
+	setenv("TRACEEVENT_PLUGIN_DIR", dirs.env, 1);
+	/* Do not look at the plugins installed on the system */
+	tep_set_flag(tep, TEP_DISABLE_SYS_PLUGINS);
+
+	CU_TEST(tep_add_plugin_path(tep, dirs.last, TEP_PLUGIN_LAST) == 0);
+	CU_TEST(tep_add_plugin_path(tep, dirs.first, TEP_PLUGIN_FIRST) == 0);
+
+	/* Only files with the suffix, in the documented order */
+	tep_load_plugins_hook(tep, ".so", plugin_hook, &hd);
+	CU_TEST(strcmp(hd.found, "first.so env.so home.so last.so ") == 0);
+	CU_TEST(!hd.bad_path);
+
+	/* Another suffix */
+	hd.found[0] = 0;
+	tep_load_plugins_hook(tep, ".txt", plugin_hook, &hd);
+	CU_TEST(strcmp(hd.found, "first.txt env.so.txt ") == 0);
+
+	/* Without a home directory */
+	hd.found[0] = 0;
+	hd.bad_path = false;
+	unsetenv("HOME");
+	tep_load_plugins_hook(tep, ".so", plugin_hook, &hd);
+	CU_TEST(strcmp(hd.found, "first.so env.so last.so ") == 0);
+	CU_TEST(!hd.bad_path);
+
+	/* Without a tep handle, only the default directories */
+	hd.found[0] = 0;
+	unsetenv("TRACEEVENT_PLUGIN_DIR");
+	setenv("HOME", dirs.home, 1);
+	tep_load_plugins_hook(NULL, ".so", plugin_hook, &hd);
+	CU_TEST(strstr(hd.found, "home.so ") != NULL);
+	CU_TEST(strstr(hd.found, "first.so") == NULL);
+	CU_TEST(strstr(hd.found, "last.so") == NULL);
+
+	/* All plugins disabled */
+	hd.found[0] = 0;
+	setenv("TRACEEVENT_PLUGIN_DIR", dirs.env, 1);
+	tep_set_flag(tep, TEP_DISABLE_PLUGINS);
+	tep_load_plugins_hook(tep, ".so", plugin_hook, &hd);
+	CU_TEST(strcmp(hd.found, "") == 0);
+	CU_TEST(tep_load_plugins(tep) == NULL);
+
+	remove_plugin_dirs(&dirs);
+ out:
+	restore_env("HOME", save_home);
+	restore_env("TRACEEVENT_PLUGIN_DIR", save_dir);
+	tep_free(tep);
+}
+
+static struct tep_plugin_option utest_options[] = {
+	{ .file = "plugin_utest.so", .name = "uopt1", .plugin_alias = "utest",
+	  .description = "string option", .value = "default" },
+	{ .file = "plugin_utest.so", .name = "uopt2",
+	  .description = "boolean option" },
+	{ .file = "plugin_utest.so", .name = "uopt3", .plugin_alias = "utest" },
+	{ .file = "plugin_utest.so", .name = "uopt4", .plugin_alias = "utest" },
+	{ .file = "plugin_utest.so", .name = "uopt5", .plugin_alias = "utest" },
+	{ .file = "plugin_utest.so", .name = "uopt6", .plugin_alias = "utest",
+	  .set = 1 },
+	{ .name = NULL },
+};
+
+static void test_plugin_options(void)
+{
+	static const char * const names[] = {
+		"utest:uopt1", "plugin_utest.so:uopt2", "utest:uopt3",
+		"utest:uopt4", "utest:uopt5", "utest:uopt6",
+	};
+	char **list;
+	int i;
+
+	/* Options set before the plugin registers them */
+	CU_TEST(tep_plugin_add_option("utest:uopt1", "early") == 0);
+	CU_TEST(tep_plugin_add_option("uopt2", "1") == 0);
+	CU_TEST(tep_plugin_add_option("other:uopt3", "1") == 0);
+
+	CU_TEST(tep_plugin_add_options("plugin_utest.so", utest_options) == 0);
+	CU_TEST(strcmp(utest_options[0].value, "early") == 0);
+	CU_TEST(utest_options[1].set == 1);
+	/* For another plugin */
+	CU_TEST(utest_options[2].set == 0);
+
+	/* Options set after */
+	CU_TEST(tep_plugin_add_option("utest:uopt1", "late") == 0);
+	CU_TEST(strcmp(utest_options[0].value, "late") == 0);
+	/* Without an alias, by the name tep_plugin_list_options() gives */
+	CU_TEST(tep_plugin_add_option("plugin_utest.so:uopt2", "0") == 0);
+	CU_TEST(utest_options[1].set == 0);
+	CU_TEST(tep_plugin_add_option("utest:uopt3", "true") == 0);
+	CU_TEST(utest_options[2].set == 1);
+	CU_TEST(tep_plugin_add_option("utest:uopt3", "FALSE") == 0);
+	CU_TEST(utest_options[2].set == 0);
+	CU_TEST(tep_plugin_add_option("utest:uopt3", "True") == 0);
+	CU_TEST(utest_options[2].set == 1);
+	/* No value toggles a boolean */
+	CU_TEST(tep_plugin_add_option("utest:uopt6", NULL) == 0);
+	CU_TEST(utest_options[5].set == 0);
+	CU_TEST(tep_plugin_add_option("utest:uopt6", NULL) == 0);
+	CU_TEST(utest_options[5].set == 1);
+
+	/* The list of options, "plugin:option" */
+	list = tep_plugin_list_options();
+	CU_TEST_FATAL(list != NULL && list != INVALID_PLUGIN_LIST_OPTION);
+	for (i = 0; list[i]; i++) {
+		if (i < (int)ARRAY_SIZE(names))
+			CU_TEST(strcmp(list[i], names[i]) == 0);
+	}
+	CU_TEST(i == ARRAY_SIZE(names));
+	tep_plugin_free_options_list(list);
+	tep_plugin_free_options_list(NULL);
+	tep_plugin_free_options_list(INVALID_PLUGIN_LIST_OPTION);
+
+	tep_plugin_remove_options(utest_options);
+	CU_TEST(tep_plugin_list_options() == NULL);
+	/* Removing them again does nothing */
+	tep_plugin_remove_options(utest_options);
+}
+
+/* The plugins built with the library, next to the utest directory */
+static int built_plugins_dir(char *dir, size_t size)
+{
+	char exe[PATH_MAX];
+	ssize_t len;
+	char *p;
+
+	len = readlink("/proc/self/exe", exe, sizeof(exe) - 1);
+	if (len < 0)
+		return -1;
+	exe[len] = 0;
+	p = strrchr(exe, '/');
+	if (!p)
+		return -1;
+	*p = 0;
+	p = strrchr(exe, '/');
+	if (!p)
+		return -1;
+	*p = 0;
+	snprintf(dir, size, "%s/plugins", exe);
+	return 0;
+}
+
+static int count_plugins(const char *dir)
+{
+	struct dirent *dent;
+	int count = 0;
+	size_t len;
+	DIR *d;
+
+	d = opendir(dir);
+	if (!d)
+		return -1;
+	while ((dent = readdir(d))) {
+		len = strlen(dent->d_name);
+		if (len > 3 && strcmp(dent->d_name + len - 3, ".so") == 0)
+			count++;
+	}
+	closedir(d);
+	return count;
+}
+
+static void test_load_plugins(void)
+{
+	char *save_home = save_env("HOME");
+	char *save_dir = save_env("TRACEEVENT_PLUGIN_DIR");
+	struct tep_plugin_list *list;
+	char dir[PATH_MAX], path[PATH_MAX + 32];
+	struct tep_handle *tep;
+	struct trace_seq s;
+	char **options;
+	struct stat st;
+	const char *p;
+	int i, n;
+
+	if (built_plugins_dir(dir, sizeof(dir)) < 0 ||
+	    snprintf(path, sizeof(path), "%s/plugin_sched_switch.so", dir) < 0 ||
+	    stat(path, &st) < 0) {
+		printf("[BUILT PLUGINS NOT FOUND] ...");
+		goto out_env;
+	}
+
+	trace_seq_init(&s);
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* Only the built plugins */
+	unsetenv("HOME");
+	unsetenv("TRACEEVENT_PLUGIN_DIR");
+	tep_set_flag(tep, TEP_DISABLE_SYS_PLUGINS);
+	CU_TEST(tep_add_plugin_path(tep, dir, TEP_PLUGIN_FIRST) == 0);
+
+	CU_TEST(strcmp(cap_print(tep, &s, 1, "%s"), CAP_EV1_SWITCH_INFO) == 0);
+	list = tep_load_plugins(tep);
+	CU_TEST_FATAL(list != NULL);
+
+	/* Every plugin, by its path */
+	trace_seq_reset(&s);
+	tep_print_plugins(&s, "<", ">\n", list);
+	trace_seq_terminate(&s);
+	CU_TEST(strstr(s.buffer, "<") == s.buffer);
+	snprintf(path, sizeof(path), "<%s/plugin_sched_switch.so>\n", dir);
+	CU_TEST(strstr(s.buffer, path) != NULL);
+	for (n = 0, p = s.buffer; (p = strchr(p, '\n')); p++)
+		n++;
+	CU_TEST(n == count_plugins(dir));
+
+	/* The sched_switch plugin prints the captured event its way */
+	CU_TEST(strcmp(cap_print(tep, &s, 1, "%s"),
+		       "init:1 [120] S ==> init:62 [120]") == 0);
+
+	/* Options of the loaded plugins */
+	options = tep_plugin_list_options();
+	CU_TEST_FATAL(options != NULL && options != INVALID_PLUGIN_LIST_OPTION);
+	for (n = 0, i = 0; options[i]; i++) {
+		if (strcmp(options[i], "ftrace:parent") == 0 ||
+		    strcmp(options[i], "ftrace:indent") == 0 ||
+		    strcmp(options[i], "ftrace:offset") == 0)
+			n++;
+	}
+	CU_TEST(n == 3);
+	tep_plugin_free_options_list(options);
+
+	/* Unloading takes the handlers and options away */
+	tep_unload_plugins(list, tep);
+	CU_TEST(strcmp(cap_print(tep, &s, 1, "%s"), CAP_EV1_SWITCH_INFO) == 0);
+	options = tep_plugin_list_options();
+	CU_TEST(options == NULL);
+	tep_plugin_free_options_list(options);
+
+	tep_free(tep);
+	trace_seq_destroy(&s);
+ out_env:
+	restore_env("HOME", save_home);
+	restore_env("TRACEEVENT_PLUGIN_DIR", save_dir);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -3045,4 +3437,7 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "trace_seq", test_trace_seq);
 	CU_add_test(suite, "debug printing", test_debug_print);
 	CU_add_test(suite, "BTF function prototypes", test_btf_list_args);
+	CU_add_test(suite, "plugin directories", test_plugin_hook);
+	CU_add_test(suite, "plugin options", test_plugin_options);
+	CU_add_test(suite, "loading plugins", test_load_plugins);
 }
-- 
2.53.0

