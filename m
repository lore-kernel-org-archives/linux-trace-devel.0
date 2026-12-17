Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528136;
	b=an/m2WKxj92LxXs8HNiZGv+KEw1LqGqTMb6b44k7PuWI/EPHz3pQQJVh8EqbiTHSLQ1R
	 3Ff9vZUtegfZPAb89S1QSWtNU9SQ2gtqelUq2+9PPaAmytCEMpWQZtyTaSI87u8L1zhwe
	 u84l0ptu8h58wrKhhm5IA5+N6b/LOaRhAFr6CVXBinmi0xcuPXa8kzMyvppyIN36TlMpf
	 t1AWXG0lXu2ycrF1fMfwRFjsVSyHP0RtMkLcKOjOMJk1FsYAq9ADxKSQDUh+4yUct0OPC
	 2isoz0YYuFck19JHBPEEOPxcZUHPHQ/F2/L4b30WQFU3i/L44dpfkhKBigqlvBn9yGA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528136;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=Kb/p2wmRg/lbbo7PbuapRXfEMoXsQufbXFJsX1Qy3to=;
	b=B9CaCdTimbG5uhQisw3yJVStigFabMCe7Ky+5okN1K7YPt1wt1xALWTCz+IFi44KPehh
	 EQONO67Qw6GA6ATFDvWv1fOinkJHYzUETxb3sjpBu1QJuPZ0nD54YBeIQM5w6o7YOHjXA
	 o3SV5pRuEiC3kjq8Z9BbEv33wgwo76vFyc6ehru9hGoBQQuBoLZiWvl+BCSto9AtyOfaY
	 PQNUpf1ZaQQxzaF1sQERSCHmSLc/9LyzV3JzZIb0Lp8sxSSe8jhLHBa15aiYR5z9NdNBe
	 Y/7WMNc7uPaiJs67znm4R0DuOhNvlMgXkNWjwqhDEGfJCFykisZhXEP4pG91580lxSw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=g4vzlpOd;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 7278B606A333
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:14 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 7278B606A333
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=g4vzlpOd
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528133;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=Kb/p2wmRg/lbbo7PbuapRXfEMoXsQufbXFJsX1Qy3to=;
	b=g4vzlpOdp+XNMDrqgOp3HX83XGI5yaFMbDz1jM2G/omOXLBDn3eNAUhkRJzhybDsUDwIun
	ln0MrGDLi+nmfaO+63XtZfogHGlhYrsDUpMuHw779jPkChOrhoP4czdgjCwLZiR8kteZQM
	f2l5bS5zy15C3u6LCqOW3ARsqhrVGOk=
Received: from mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-140-dDYA_xpiOmCK5oAfJODSVw-1; Thu,
 17 Dec 2026 17:22:11 +0000
X-MC-Unique: dDYA_xpiOmCK5oAfJODSVw-1
X-Mimecast-MFC-AGG-ID: dDYA_xpiOmCK5oAfJODSVw_1797528130
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 47FFF19560B3;
	Thu, 17 Dec 2026 17:22:10 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 1CF4D3000F09;
	Thu, 17 Dec 2026 17:22:08 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 09/40] trace-cmd: libtracecmd: Use size_t for size variables and arguments
Date: Thu, 17 Dec 2026 18:21:23 +0100
Message-ID: <20261217172154.749973-10-jmarchan@redhat.com>
In-Reply-To: <20261217172154.749973-1-jmarchan@redhat.com>
References: <20261217172154.749973-1-jmarchan@redhat.com>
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
X-Scanned-By: MIMEDefang 3.4.1 on 10.30.177.4

Several functions take a size or a length as a signed int, while the
values they receive come from a trace.dat file or from the network as
unsigned 32 bits quantities. A malicious size such as 0xFFFFFFFF ends
up as a negative int and bypasses the "size < sizeof(...)" style of
bounds checks, as is the case for instance in dump_options_read().

Change those size and length parameters and variables from signed int
to size_t consistently, and add the few missing checks that the signed
arithmetic used to hide.

Files modified:

tracecmd/trace-dump.c:
  - read_fd(), read_compressed(), read_file_bytes(): int len => size_t len
  - read_dump_string(): int size => size_t size
  - read_file_number(): int size => size_t size
  - dump_option_int(), dump_option_xlong(): int size => size_t size
  - dump_option_string(), dump_option_buffer(): int size => size_t size
  - dump_option_timeshift(): int size => size_t size
  - dump_option_guest(): int size => size_t size
    Also check that the option is big enough for the guest name, the
    trace id and the CPU count before parsing them.
  - dump_option_tsc2nsec(): int size => size_t size
  - dump_option_section(): unsigned int size => size_t size
  - dump_option_done(): int size => size_t size
  - dump_options_read(): size_t size variable, reads from file as
    unsigned int

tracecmd/trace-read.c:
  - read_file_fd(): int len => size_t len, int r => ssize_t r

lib/trace-cmd/trace-compress.c:
  - read_fd(): int len => size_t len

lib/trace-cmd/trace-input.c:
  - regex_event_buf(): int size => size_t size
  - tracecmd_translate_data(): int size => size_t size
  - tsync_cpu_offsets_load(): int size => size_t size
  - trace_guest_load(): int size => size_t size
    Also make sure that the size is at least the bare minimum.
  - handle_option_done(): int size => size_t size
  - save_read_number(), save_read_string():
    int *data_size => size_t *data_size
    save_read_string() now uses strndup() to stay within the buffer.
  - handle_buffer_option(): int size => size_t size
  - handle_options(): size_t size variable, reads from file as unsigned int
  - tracecmd_parse_trace_clock(): int size => size_t size

lib/trace-cmd/trace-msg.c:
  - msg_read(): u32 size => size_t size
  - msg_read_extra(): int size => size_t size, reject sizes above INT_MAX
  - tracecmd_msg_data_send(): int size => size_t size, reject sizes above
    INT_MAX

lib/trace-cmd/trace-output.c:
  - tracecmd_add_option(): int size => size_t size

lib/trace-cmd/trace-recorder.c:
  - append_file(): int size => size_t size

lib/trace-cmd/include/private/trace-cmd-private.h:
  - tracecmd_parse_trace_clock() declaration: int size => size_t size

All format specifiers updated (%d => %zu for size_t).

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 .../include/private/trace-cmd-private.h       |  2 +-
 lib/trace-cmd/trace-compress.c                |  2 +-
 lib/trace-cmd/trace-input.c                   | 54 +++++++------
 lib/trace-cmd/trace-msg.c                     | 11 ++-
 lib/trace-cmd/trace-output.c                  |  2 +-
 lib/trace-cmd/trace-recorder.c                |  2 +-
 tracecmd/trace-dump.c                         | 78 ++++++++++---------
 tracecmd/trace-read.c                         |  4 +-
 8 files changed, 83 insertions(+), 72 deletions(-)

diff --git a/lib/trace-cmd/include/private/trace-cmd-private.h b/lib/trace-cmd/include/private/trace-cmd-private.h
index 33fa2f80..74b90fab 100644
--- a/lib/trace-cmd/include/private/trace-cmd-private.h
+++ b/lib/trace-cmd/include/private/trace-cmd-private.h
@@ -215,7 +215,7 @@ unsigned long tracecmd_get_flags(struct tracecmd_input *handle);
 enum tracecmd_file_states tracecmd_get_file_state(struct tracecmd_input *handle);
 int tracecmd_enable_tsync(struct tracecmd_input *handle, bool enable);
 
-void tracecmd_parse_trace_clock(struct tracecmd_input *handle, char *file, int size);
+void tracecmd_parse_trace_clock(struct tracecmd_input *handle, char *file, size_t size);
 
 int tracecmd_make_pipe(struct tracecmd_input *handle, int cpu, int fd, int cpus);
 
diff --git a/lib/trace-cmd/trace-compress.c b/lib/trace-cmd/trace-compress.c
index fe4ab84a..5ed82834 100644
--- a/lib/trace-cmd/trace-compress.c
+++ b/lib/trace-cmd/trace-compress.c
@@ -41,7 +41,7 @@ struct tracecmd_compression {
 	void				*context;
 };
 
-static ssize_t read_fd(int fd, char *dst, int len)
+static ssize_t read_fd(int fd, char *dst, size_t len)
 {
 	size_t size = 0;
 	ssize_t r;
diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index 2ee44edf..549bd420 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -645,7 +645,7 @@ static int read_header_files(struct tracecmd_input *handle)
 	return -1;
 }
 
-static int regex_event_buf(const char *file, int size, regex_t *epreg)
+static int regex_event_buf(const char *file, size_t size, regex_t *epreg)
 {
 	char *buf;
 	char *line;
@@ -2461,7 +2461,7 @@ tracecmd_get_cursor(struct tracecmd_input *handle, int cpu)
  */
 struct tep_record *
 tracecmd_translate_data(struct tracecmd_input *handle,
-			void *ptr, int size)
+			void *ptr, size_t size)
 {
 	struct tep_handle *pevent = handle->pevent;
 	struct tep_record *record;
@@ -3605,7 +3605,7 @@ static int tsync_offset_cmp(const void *a, const void *b)
 			safe_read(ts_offsets->ts_samples[ii].type, 8);	\
 	} while (0)
 
-static int tsync_cpu_offsets_load(struct tracecmd_input *handle, char *buf, int size)
+static int tsync_cpu_offsets_load(struct tracecmd_input *handle, char *buf, size_t size)
 {
 	struct tep_handle *tep = handle->pevent;
 	struct timesync_offsets *ts_offsets;
@@ -3701,10 +3701,11 @@ static void trace_guests_free(struct tracecmd_input *handle)
 	}
 }
 
-static int trace_guest_load(struct tracecmd_input *handle, char *buf, int size)
+static int trace_guest_load(struct tracecmd_input *handle, char *buf, size_t size)
 {
 	struct guest_trace_info *guest = NULL;
 	unsigned int cpu;
+	size_t len, min_size = sizeof(long long) + sizeof(int) + 1;
 	int i;
 
 	guest = calloc(1, sizeof(struct guest_trace_info));
@@ -3720,20 +3721,23 @@ static int trace_guest_load(struct tracecmd_input *handle, char *buf, int size)
 	 *	int (4 bytes) Host PID, running the guest CPU
 	 */
 
-	guest->name = strndup(buf, size);
+	/*
+	 * Make sure the size is enough for at least an empty string,
+	 * the trace-id and number of CPUs
+	 */
+	if (size < min_size)
+		goto error;
+	guest->name = strndup(buf, size - min_size);
 	if (!guest->name)
 		goto error;
-	buf += strlen(guest->name) + 1;
-	size -= strlen(guest->name) + 1;
+	len = strlen(guest->name) + 1;
+	buf += len;
+	size -= len;
 
-	if (size < sizeof(long long))
-		goto error;
 	guest->trace_id = tep_read_number(handle->pevent, buf, sizeof(long long));
 	buf += sizeof(long long);
 	size -= sizeof(long long);
 
-	if (size < sizeof(int))
-		goto error;
 	guest->vcpu_count = tep_read_number(handle->pevent, buf, sizeof(int));
 	buf += sizeof(int);
 	size -= sizeof(int);
@@ -3913,7 +3917,7 @@ __hidden unsigned long long tcmd_get_last_option_offset(struct tracecmd_input *h
 	return handle->options_last_offset;
 }
 
-static int handle_option_done(struct tracecmd_input *handle, char *buf, int size)
+static int handle_option_done(struct tracecmd_input *handle, char *buf, size_t size)
 {
 	unsigned long long offset;
 
@@ -3934,7 +3938,7 @@ static int handle_option_done(struct tracecmd_input *handle, char *buf, int size
 	return handle_options(handle);
 }
 
-static inline int save_read_number(struct tep_handle *tep, char *data, int *data_size,
+static inline int save_read_number(struct tep_handle *tep, char *data, size_t *data_size,
 				   int *read_pos, int bytes, unsigned long long *num)
 {
 	if (bytes > *data_size)
@@ -3946,28 +3950,26 @@ static inline int save_read_number(struct tep_handle *tep, char *data, int *data
 	return 0;
 }
 
-static inline char *save_read_string(char *data, int *data_size, int *read_pos)
+static inline char *save_read_string(char *data, size_t *data_size, int *read_pos)
 {
 	char *str;
+	size_t len;
 
 	if (*data_size < 1)
 		return NULL;
 
-	str = strdup(data + *read_pos);
+	str = strndup(data + *read_pos, *data_size - 1);
 	if (!str)
 		return NULL;
-	*data_size -= (strlen(str) + 1);
-	if (*data_size < 0) {
-		free(str);
-		return NULL;
-	}
-	*read_pos += (strlen(str) + 1);
+	len = strlen(str) + 1;
+	*data_size -= len;
+	*read_pos += len;
 
 	return str;
 }
 
 static int handle_buffer_option(struct tracecmd_input *handle,
-				unsigned short id, char *data, int size)
+				unsigned short id, char *data, size_t size)
 {
 	struct input_buffer_instance *buff;
 	struct cpu_file_data *cpu_data;
@@ -4075,7 +4077,8 @@ static int handle_options(struct tracecmd_input *handle)
 {
 	long long offset;
 	unsigned short option;
-	unsigned int size;
+	unsigned int size_u32;
+	size_t size;
 	unsigned short id, flags;
 	char *cpustats = NULL;
 	struct hook_list *hook;
@@ -4107,9 +4110,10 @@ static int handle_options(struct tracecmd_input *handle)
 			break;
 
 		/* next 4 bytes is the size of the option */
-		ret = read4(handle, &size);
+		ret = read4(handle, &size_u32);
 		if (ret)
 			goto out;
+		size = size_u32;
 		free(buf);
 		buf = malloc(size);
 		if (!buf) {
@@ -4648,7 +4652,7 @@ static void extract_trace_clock(struct tracecmd_input *handle, char *line)
 }
 
 void tracecmd_parse_trace_clock(struct tracecmd_input *handle,
-				char *file, int size __maybe_unused)
+				char *file, size_t size __maybe_unused)
 {
 	char *line;
 	char *next = NULL;
diff --git a/lib/trace-cmd/trace-msg.c b/lib/trace-cmd/trace-msg.c
index 8d15ce07..ba2ca904 100644
--- a/lib/trace-cmd/trace-msg.c
+++ b/lib/trace-cmd/trace-msg.c
@@ -338,7 +338,7 @@ static int msg_send_nofree(struct tracecmd_msg_handle *msg_handle, struct tracec
 	return ret;
 }
 
-static int msg_read(int fd, void *buf, u32 size, int *n)
+static int msg_read(int fd, void *buf, size_t size, int *n)
 {
 	ssize_t r;
 
@@ -360,11 +360,14 @@ static int msg_read(int fd, void *buf, u32 size, int *n)
 static char scratch_buf[MSG_MAX_LEN];
 
 static int msg_read_extra(int fd, struct tracecmd_msg *msg,
-			  int *n, int size)
+			  int *n, size_t size)
 {
 	int cmd, cmd_size, rsize;
 	int ret;
 
+	if (size > INT_MAX)
+		return -EINVAL;
+
 	cmd = ntohl(msg->hdr.cmd);
 	if (cmd < 0 || cmd >= MSG_NR_COMMANDS)
 		return -EINVAL;
@@ -793,7 +796,7 @@ int tracecmd_msg_cont(struct tracecmd_msg_handle *msg_handle)
 }
 
 int tracecmd_msg_data_send(struct tracecmd_msg_handle *msg_handle,
-			   const char *buf, int size)
+			   const char *buf, size_t size)
 {
 	struct tracecmd_msg msg;
 	int n;
@@ -803,6 +806,8 @@ int tracecmd_msg_data_send(struct tracecmd_msg_handle *msg_handle,
 	/* Don't bother doing anything if there's nothing to do */
 	if (!size)
 		return 0;
+	if (size > INT_MAX)
+		return -EINVAL;
 
 	tracecmd_msg_init(MSG_SEND_DATA, &msg);
 
diff --git a/lib/trace-cmd/trace-output.c b/lib/trace-cmd/trace-output.c
index 3ef6db6b..8fd66024 100644
--- a/lib/trace-cmd/trace-output.c
+++ b/lib/trace-cmd/trace-output.c
@@ -1803,7 +1803,7 @@ tracecmd_add_option_v(struct tracecmd_output *handle,
  */
 struct tracecmd_option *
 tracecmd_add_option(struct tracecmd_output *handle,
-		    unsigned short id, int size, const void *data)
+		    unsigned short id, size_t size, const void *data)
 {
 	struct iovec vect;
 
diff --git a/lib/trace-cmd/trace-recorder.c b/lib/trace-cmd/trace-recorder.c
index 906fa7f1..53cc800e 100644
--- a/lib/trace-cmd/trace-recorder.c
+++ b/lib/trace-cmd/trace-recorder.c
@@ -45,7 +45,7 @@ struct tracecmd_recorder {
 	unsigned	flags;
 };
 
-static int append_file(int size, int dst, int src)
+static int append_file(size_t size, int dst, int src)
 {
 	char buf[size];
 	int r;
diff --git a/tracecmd/trace-dump.c b/tracecmd/trace-dump.c
index 6b115bf5..f3b5c4fd 100644
--- a/tracecmd/trace-dump.c
+++ b/tracecmd/trace-dump.c
@@ -70,7 +70,7 @@ enum dump_items verbosity;
 			tracecmd_plog(fmt, ##__VA_ARGS__);	\
 	} while (0)
 
-static int read_fd(int fd, char *dst, int len)
+static int read_fd(int fd, char *dst, size_t len)
 {
 	size_t size = 0;
 	int r;
@@ -89,7 +89,7 @@ static int read_fd(int fd, char *dst, int len)
 	return size;
 }
 
-static int read_compressed(int fd, char *dst, int len)
+static int read_compressed(int fd, char *dst, size_t len)
 {
 
 	if (read_compress)
@@ -127,7 +127,7 @@ static int read_file_string(int fd, char *dst, int len)
 	return 0;
 }
 
-static int read_file_bytes(int fd, char *dst, int len)
+static int read_file_bytes(int fd, char *dst, size_t len)
 {
 	int ret;
 
@@ -135,15 +135,15 @@ static int read_file_bytes(int fd, char *dst, int len)
 	return ret < 0 ? ret : 0;
 }
 
-static void read_dump_string(int fd, int size, enum dump_items id)
+static void read_dump_string(int fd, size_t size, enum dump_items id)
 {
 	char buf[DUMP_SIZE];
-	int lsize;
+	size_t lsize;
 
 	while (size) {
 		lsize = (size < DUMP_SIZE) ? size : DUMP_SIZE - 1;
 		if (read_file_bytes(fd, buf, lsize))
-			die("cannot read %d bytes", lsize);
+			die("cannot read %zu bytes", lsize);
 		buf[lsize] = 0;
 		do_print(id, "%s", buf);
 		size -= lsize;
@@ -152,7 +152,7 @@ static void read_dump_string(int fd, int size, enum dump_items id)
 	do_print(id, "\n");
 }
 
-static int read_file_number(int fd, void *digit, int size)
+static int read_file_number(int fd, void *digit, size_t size)
 {
 	unsigned long long val;
 	char buf[8];
@@ -449,9 +449,9 @@ static void dump_cpus_count(int fd)
 	do_print(SUMMARY, "\t%d [CPUs with tracing data]\n", trace_cpus);
 }
 
-static void dump_option_string(int fd, int size, char *desc)
+static void dump_option_string(int fd, size_t size, char *desc)
 {
-	do_print(OPTIONS, "\t\t[Option %s, %d bytes]\n", desc, size);
+	do_print(OPTIONS, "\t\t[Option %s, %zu bytes]\n", desc, size);
 	if (size)
 		read_dump_string(fd, size, OPTIONS);
 }
@@ -488,7 +488,7 @@ static void dump_section_header(int fd, enum dump_items v, unsigned short *flags
 		*flags = fl;
 }
 
-static void dump_option_buffer(int fd, unsigned short option, int size)
+static void dump_option_buffer(int fd, unsigned short option, size_t size)
 {
 	unsigned long long total_size = 0;
 	unsigned long long data_size;
@@ -503,7 +503,7 @@ static void dump_option_buffer(int fd, unsigned short option, int size)
 	int i;
 
 	if (size < 8)
-		die("broken buffer option with size %d", size);
+		die("broken buffer option with size %zu", size);
 
 	if (read_file_number(fd, &offset, 8))
 		die("cannot read the offset of the buffer option");
@@ -512,7 +512,7 @@ static void dump_option_buffer(int fd, unsigned short option, int size)
 		die("cannot read the name of the buffer option");
 
 	if (file_version < FILE_VERSION_SECTIONS) {
-		do_print(OPTIONS|FLYRECORD, "\t\t[Option BUFFER, %d bytes]\n", size);
+		do_print(OPTIONS|FLYRECORD, "\t\t[Option BUFFER, %zu bytes]\n", size);
 		do_print(OPTIONS|FLYRECORD, "%lld [offset]\n", offset);
 		do_print(OPTIONS|FLYRECORD, "\"%s\" [name]\n", name);
 		return;
@@ -527,7 +527,7 @@ static void dump_option_buffer(int fd, unsigned short option, int size)
 	if (lseek(fd, current, SEEK_SET) == (off_t)-1)
 		die("cannot go back to buffer option");
 
-	do_print(OPTIONS|FLYRECORD, "\t\t[Option BUFFER, %d bytes]\n", size);
+	do_print(OPTIONS|FLYRECORD, "\t\t[Option BUFFER, %zu bytes]\n", size);
 	do_print(OPTIONS|FLYRECORD, "%lld [offset]\n", offset);
 	do_print(OPTIONS|FLYRECORD, "\"%s\" [name]\n", name);
 
@@ -567,20 +567,20 @@ static void dump_option_buffer(int fd, unsigned short option, int size)
 
 }
 
-static void dump_option_int(int fd, int size, char *desc)
+static void dump_option_int(int fd, size_t size, char *desc)
 {
 	int val;
 
-	do_print(OPTIONS, "\t\t[Option %s, %d bytes]\n", desc, size);
+	do_print(OPTIONS, "\t\t[Option %s, %zu bytes]\n", desc, size);
 	read_file_number(fd, &val, size);
 	do_print(OPTIONS, "%d\n", val);
 }
 
-static void dump_option_xlong(int fd, int size, char *desc)
+static void dump_option_xlong(int fd, size_t size, char *desc)
 {
 	long long val;
 
-	do_print(OPTIONS, "\t\t[Option %s, %d bytes]\n", desc, size);
+	do_print(OPTIONS, "\t\t[Option %s, %zu bytes]\n", desc, size);
 	read_file_number(fd, &val, size);
 	do_print(OPTIONS, "0x%llX\n", val);
 }
@@ -593,7 +593,7 @@ struct time_shift_cpu {
 	unsigned long long *times;
 };
 
-static void dump_option_timeshift(int fd, int size)
+static void dump_option_timeshift(int fd, size_t size)
 {
 	struct time_shift_cpu *cpus_data;
 	long long trace_id;
@@ -609,10 +609,10 @@ static void dump_option_timeshift(int fd, int size)
 	 * long long array of size [count] of timestamp offsets.
 	 */
 	if (size < 12) {
-		do_print(OPTIONS, "Broken time shift option, size %s", size);
+		do_print(OPTIONS, "Broken time shift option, size %zu", size);
 		return;
 	}
-	do_print(OPTIONS, "\t\t[Option TimeShift, %d bytes]\n", size);
+	do_print(OPTIONS, "\t\t[Option TimeShift, %zu bytes]\n", size);
 	read_file_number(fd, &trace_id, 8);
 	size -= 8;
 	do_print(OPTIONS, "0x%llX [peer's trace id]\n", trace_id);
@@ -691,15 +691,16 @@ static void dump_option_timeshift(int fd, int size)
 	free(cpus_data);
 }
 
-void dump_option_guest(int fd, int size)
+void dump_option_guest(int fd, size_t size)
 {
 	unsigned long long trace_id;
 	char *buf, *p;
+	size_t len;
 	int cpu, pid;
 	int cpus;
 	int i;
 
-	do_print(OPTIONS, "\t\t[Option GUEST, %d bytes]\n", size);
+	do_print(OPTIONS, "\t\t[Option GUEST, %zu bytes]\n", size);
 
 	/*
 	 * Guest name, null terminated string
@@ -715,20 +716,19 @@ void dump_option_guest(int fd, int size)
 	if (read_file_bytes(fd, buf, size))
 		goto out;
 
+	len = strnlen(buf, size) + 1;
+	if (len + sizeof(long long) + sizeof(int) > size)
+		goto out;
 	p = buf;
 	do_print(OPTIONS, "%s [Guest name]\n", p);
-	size -= strlen(buf) + 1;
-	p += strlen(buf) + 1;
+	size -= len;
+	p += len;
 
-	if (size < sizeof(long long))
-		goto out;
 	trace_id = tep_read_number(tep, p, sizeof(long long));
 	size -= sizeof(long long);
 	p += sizeof(long long);
 	do_print(OPTIONS, "0x%llX [trace id]\n", trace_id);
 
-	if (size < sizeof(int))
-		goto out;
 	cpus = tep_read_number(tep, p, sizeof(int));
 	size -= sizeof(int);
 	p += sizeof(int);
@@ -750,12 +750,12 @@ void dump_option_guest(int fd, int size)
 	free(buf);
 }
 
-void dump_option_tsc2nsec(int fd, int size)
+void dump_option_tsc2nsec(int fd, size_t size)
 {
 	int mult, shift;
 	unsigned long long offset;
 
-	do_print(OPTIONS, "\n\t\t[Option TSC2NSEC, %d bytes]\n", size);
+	do_print(OPTIONS, "\n\t\t[Option TSC2NSEC, %zu bytes]\n", size);
 
 	if (read_file_number(fd, &mult, 4))
 		die("cannot read tsc2nsec multiplier");
@@ -766,7 +766,7 @@ void dump_option_tsc2nsec(int fd, int size)
 	do_print(OPTIONS, "%d %d %llu [multiplier, shift, offset]\n", mult, shift, offset);
 }
 
-static void dump_option_section(int fd, unsigned int size,
+static void dump_option_section(int fd, size_t size,
 				unsigned short id, char *desc, enum dump_items v)
 {
 	struct file_section *sec;
@@ -782,7 +782,7 @@ static void dump_option_section(int fd, unsigned int size,
 	if (read_file_number(fd, &sec->offset, 8))
 		die("cannot read the option %d offset", id);
 
-	do_print(OPTIONS, "\t\t[Option %s, %d bytes] @ %lld\n", desc, size, sec->offset);
+	do_print(OPTIONS, "\t\t[Option %s, %zu bytes] @ %lld\n", desc, size, sec->offset);
 }
 
 static void dump_sections(int fd, int count)
@@ -831,11 +831,11 @@ static void dump_sections(int fd, int count)
 
 static int dump_options_read(int fd);
 
-static int dump_option_done(int fd, int size)
+static int dump_option_done(int fd, size_t size)
 {
 	unsigned long long offset;
 
-	do_print(OPTIONS, "\t\t[Option DONE, %d bytes]\n", size);
+	do_print(OPTIONS, "\t\t[Option DONE, %zu bytes]\n", size);
 
 	if (file_version < FILE_VERSION_SECTIONS || size < 8)
 		return 0;
@@ -859,7 +859,8 @@ static int dump_options_read(int fd)
 {
 	unsigned short flags = 0;
 	unsigned short option;
-	unsigned int size;
+	unsigned int size_u32;
+	size_t size;
 	int count = 0;
 
 	if (file_version >= FILE_VERSION_SECTIONS)
@@ -873,8 +874,9 @@ static int dump_options_read(int fd)
 			die("cannot read the option id");
 		if (option == TRACECMD_OPTION_DONE && file_version < FILE_VERSION_SECTIONS)
 			break;
-		if (read_file_number(fd, &size, 4))
+		if (read_file_number(fd, &size_u32, 4))
 			die("cannot read the option size");
+		size = size_u32;
 
 		count++;
 		switch (option) {
@@ -889,7 +891,7 @@ static int dump_options_read(int fd)
 			dump_option_buffer(fd, option, size);
 			break;
 		case TRACECMD_OPTION_TRACECLOCK:
-			do_print(OPTIONS, "\t\t[Option TRACECLOCK, %d bytes]\n", size);
+			do_print(OPTIONS, "\t\t[Option TRACECLOCK, %zu bytes]\n", size);
 			read_dump_string(fd, size, OPTIONS | CLOCK);
 			has_clock = 1;
 			break;
@@ -953,7 +955,7 @@ static int dump_options_read(int fd)
 			count += dump_option_done(fd, size);
 			return count;
 		default:
-			do_print(OPTIONS, " %d %d\t[Unknown option, size - skipping]\n",
+			do_print(OPTIONS, " %d %zu\t[Unknown option, size - skipping]\n",
 				 option, size);
 			do_lseek(fd, size, SEEK_CUR);
 			break;
diff --git a/tracecmd/trace-read.c b/tracecmd/trace-read.c
index efed4e83..4e05fa34 100644
--- a/tracecmd/trace-read.c
+++ b/tracecmd/trace-read.c
@@ -1368,10 +1368,10 @@ static void parse_cpulist(const char *cpu_str)
 	} while (*s != '\0');
 }
 
-static void read_file_fd(int fd, char *dst, int len)
+static void read_file_fd(int fd, char *dst, size_t len)
 {
 	size_t size = 0;
-	int r;
+	ssize_t r;
 
 	do {
 		r = read(fd, dst+size, len);
-- 
2.56.1

