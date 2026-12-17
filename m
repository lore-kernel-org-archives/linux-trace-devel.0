Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528146;
	b=EmrEy5s7SJAehTS5/ylnPcOOkBWbDpKe1f0zIpQNG5nW3el/FhriUVj3qugoI9zO3E+C
	 KzK0jvGMkBHTzlXWXiMCJSIbwI5iNlgm6a6Jog2S17PJSz71HISJP/dXWFoFn0sSS2kTn
	 WRUhAG+fCQxsbFN5HlFs20iZzTXMD3ZM2MnTxToQMr22bSoBIN2YCyd0+MODPyk/cduMr
	 Nglg12qugpMqEybL2OX2kjmgtKH3XCcP6sxaqnKpd6iVbAjn51A8zuF7oa/gZ12jUybg5
	 5Ap5v+eAA1BcbJHRkAoJJ4CcZXvxbcc1+02b1MwK9exv3B1IkDn+10K+0Zofa91iQTg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528146;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=Mw0cklJpiBMuEzoTtlZfRG9p3GrDciuPGIUmzVuLSuo=;
	b=HFOPBhKCRMTjcaTcbpJ4OCZgMLcqAF5riWo+ABXahZFXzGgJoQz2/GQQtCsY5UNZSHIX
	 MI1smKmLDMKrLIMqu6J31IFmcuJrcQdPCJZV2M6036YHtyhN23Jg5FCsgjmu6nbCYit8T
	 hVmPNaJOn3W5s4QuqOLlLKOZs3SpgGkpqnMainDH3jEFQYVaQqlS4yeJ7TPnsT9kt+hxy
	 0RTtTfXGluofKg+e/JW2RTrxVVVMEqPXlQyArOsFXwCPtuEouINhgol27aFRfXl4dxBzJ
	 1vq38UWJp4j7aaHcLQWLmEECspEkSiFTvLjEQaG4ujyb6wMAPtJ/STW86nhfT1VbCBQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=H1LHXKfD;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 947C3606A32F
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:22 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 947C3606A32F
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=H1LHXKfD
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528141;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=Mw0cklJpiBMuEzoTtlZfRG9p3GrDciuPGIUmzVuLSuo=;
	b=H1LHXKfDViHqNgc5lN95tYbgN0dVfa6tyi3458tFaWpRGTttAeBTAsJHIElFXzKzWJCzwZ
	0cYUnZed34CCY5+ol4EZlNpvxDi++9DXpKPKqe2wupiHjEgvFahmV51gA/xFESBAsycKN+
	57VROjJb8aYe+6IoHNNu5/ZI3pYN7QM=
Received: from mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-624-uGFWFYovOkymcfgJ7_a3NA-1; Thu,
 17 Dec 2026 17:22:19 +0000
X-MC-Unique: uGFWFYovOkymcfgJ7_a3NA-1
X-Mimecast-MFC-AGG-ID: uGFWFYovOkymcfgJ7_a3NA_1797528138
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 8C8B519560AD;
	Thu, 17 Dec 2026 17:22:18 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 8DB6530000E7;
	Thu, 17 Dec 2026 17:22:17 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 15/40] libtracecmd: Add size checks to handle_options
Date: Thu, 17 Dec 2026 18:21:29 +0100
Message-ID: <20261217172154.749973-16-jmarchan@redhat.com>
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

Make sure that the size is at least the expected size of the option
when it is known and skip the option if it isn't. Allow the option
size to be bigger than expected for forward compatibility.

Make sure that string sizes are not zero and that strings are
null-terminated.

The TRACECMD_OPTION_TRACECLOCK is special as it usually contains a
string, but can also be empty.

This prevents out-of-bound accesses.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 .../include/private/trace-cmd-private.h       | 54 +++++++++++++++++--
 lib/trace-cmd/trace-input.c                   | 43 +++++++++++++--
 2 files changed, 89 insertions(+), 8 deletions(-)

diff --git a/lib/trace-cmd/include/private/trace-cmd-private.h b/lib/trace-cmd/include/private/trace-cmd-private.h
index 74b90fab..0b02f25d 100644
--- a/lib/trace-cmd/include/private/trace-cmd-private.h
+++ b/lib/trace-cmd/include/private/trace-cmd-private.h
@@ -165,6 +165,54 @@ enum {
 	TRACECMD_OPTION_MAX,
 };
 
+enum {
+	TRACECMD_OPTION_TYPE_INTEGER,
+	TRACECMD_OPTION_TYPE_STRING,
+	TRACECMD_OPTION_TYPE_STRINGS,
+	TRACECMD_OPTION_TYPE_STRING_OR_EMPTY,
+	TRACECMD_OPTION_TYPE_STRUCT
+};
+
+#define TRACECMD_OPTION_SIZE_VARY ((size_t) -1)
+
+struct option_type {
+	unsigned short type;
+	size_t size;
+};
+
+static const struct option_type tracecmd_options[] = {
+	[TRACECMD_OPTION_DONE]		= {TRACECMD_OPTION_TYPE_INTEGER, 8},
+	[TRACECMD_OPTION_DATE]		= {TRACECMD_OPTION_TYPE_STRING, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_CPUSTAT]	= {TRACECMD_OPTION_TYPE_STRING, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_BUFFER]	= {TRACECMD_OPTION_TYPE_STRUCT, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_TRACECLOCK]	= {TRACECMD_OPTION_TYPE_STRING_OR_EMPTY,
+		TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_UNAME]		= {TRACECMD_OPTION_TYPE_STRING, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_HOOK]		= {TRACECMD_OPTION_TYPE_STRING, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_OFFSET]	= {TRACECMD_OPTION_TYPE_STRING, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_CPUCOUNT]	= {TRACECMD_OPTION_TYPE_INTEGER, 4},
+	[TRACECMD_OPTION_VERSION]	= {TRACECMD_OPTION_TYPE_STRING, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_PROCMAPS]	= {TRACECMD_OPTION_TYPE_STRING, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_TRACEID]	= {TRACECMD_OPTION_TYPE_INTEGER, 8},
+	[TRACECMD_OPTION_TIME_SHIFT]	= {TRACECMD_OPTION_TYPE_STRUCT, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_GUEST]		= {TRACECMD_OPTION_TYPE_STRUCT, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_TSC2NSEC]	= {TRACECMD_OPTION_TYPE_STRUCT, 16},
+	[TRACECMD_OPTION_STRINGS]	= {TRACECMD_OPTION_TYPE_STRINGS, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_HEADER_INFO]	= {TRACECMD_OPTION_TYPE_INTEGER, 8},
+	[TRACECMD_OPTION_FTRACE_EVENTS]	= {TRACECMD_OPTION_TYPE_INTEGER, 8},
+	[TRACECMD_OPTION_EVENT_FORMATS]	= {TRACECMD_OPTION_TYPE_INTEGER, 8},
+	[TRACECMD_OPTION_KALLSYMS]	= {TRACECMD_OPTION_TYPE_INTEGER, 8},
+	[TRACECMD_OPTION_PRINTK]	= {TRACECMD_OPTION_TYPE_INTEGER, 8},
+	[TRACECMD_OPTION_CMDLINES]	= {TRACECMD_OPTION_TYPE_INTEGER, 8},
+	[TRACECMD_OPTION_BUFFER_TEXT]	= {TRACECMD_OPTION_TYPE_STRUCT, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_BTF_FILE]	= {TRACECMD_OPTION_TYPE_INTEGER, 8},
+	[TRACECMD_OPTION_LAST_BOOT_INFO] = {TRACECMD_OPTION_TYPE_STRING, TRACECMD_OPTION_SIZE_VARY},
+	[TRACECMD_OPTION_MODULES_FILE]	= {TRACECMD_OPTION_TYPE_INTEGER, 8}
+};
+
+_Static_assert(sizeof(tracecmd_options) == TRACECMD_OPTION_MAX * sizeof(struct option_type),
+	       "tracecmd_options[] size does not match the TRACECMD_OPTION enum size");
+
 enum {
 	TRACECMD_FL_IGNORE_DATE		= (1 << 0),
 	TRACECMD_FL_BUFFER_INSTANCE	= (1 << 1),
@@ -242,7 +290,7 @@ tracecmd_peek_next_data(struct tracecmd_input *handle, int *rec_cpu);
 
 struct tep_record *
 tracecmd_translate_data(struct tracecmd_input *handle,
-			void *ptr, int size);
+			void *ptr, size_t size);
 struct tep_record *
 tracecmd_read_cpu_last(struct tracecmd_input *handle, int cpu);
 int tracecmd_refresh_record(struct tracecmd_input *handle,
@@ -312,7 +360,7 @@ struct tracecmd_output *tracecmd_create_file_latency(const char *output_file, in
 						     int file_version, const char *compression);
 
 struct tracecmd_option *tracecmd_add_option(struct tracecmd_output *handle,
-					    unsigned short id, int size,
+					    unsigned short id, size_t size,
 					    const void *data);
 struct tracecmd_option *
 tracecmd_add_option_v(struct tracecmd_output *handle,
@@ -407,7 +455,7 @@ void tracecmd_msg_handle_close(struct tracecmd_msg_handle *msg_handle);
 int tracecmd_msg_send_init_data(struct tracecmd_msg_handle *msg_handle,
 				unsigned int **client_ports);
 int tracecmd_msg_data_send(struct tracecmd_msg_handle *msg_handle,
-			       const char *buf, int size);
+			       const char *buf, size_t size);
 int tracecmd_msg_finish_sending_data(struct tracecmd_msg_handle *msg_handle);
 int tracecmd_msg_flush_data(struct tracecmd_msg_handle *msg_handle);
 int tracecmd_msg_send_close_msg(struct tracecmd_msg_handle *msg_handle);
diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index a62f115b..14bb4443 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -4073,6 +4073,35 @@ static int handle_buffer_option(struct tracecmd_input *handle,
 	return -1;
 }
 
+static int check_option(unsigned short option, char *buf, size_t size)
+{
+	struct option_type t;
+
+	/*
+	 * Let the default case handle unknown options and we don't
+	 * want to skip the handling of TRACECMD_OPTION_DONE (the size
+	 * is already checked in handle_option_done()).
+	 */
+	if (option >= TRACECMD_OPTION_MAX || option == TRACECMD_OPTION_DONE)
+		return 0;
+
+	t = tracecmd_options[option];
+	if (t.size != TRACECMD_OPTION_SIZE_VARY && size < t.size)
+		return -ENOTSUP;
+
+	if (t.type == TRACECMD_OPTION_TYPE_STRING
+	   || t.type == TRACECMD_OPTION_TYPE_STRINGS) {
+		if (size == 0)
+			return -ENOTSUP;
+		buf[size-1] = '\0';
+	}
+
+	if (t.type == TRACECMD_OPTION_TYPE_STRING_OR_EMPTY && size > 0)
+		buf[size-1] = '\0';
+
+	return 0;
+}
+
 static int handle_options(struct tracecmd_input *handle)
 {
 	long long offset;
@@ -4123,6 +4152,12 @@ static int handle_options(struct tracecmd_input *handle)
 		ret = do_read_check(handle, buf, size);
 		if (ret)
 			goto out;
+		ret = check_option(option, buf, size);
+		if (ret) {
+			if (ret == -ENOTSUP)
+				continue;
+			goto out;
+		}
 
 		switch (option) {
 		case TRACECMD_OPTION_DATE:
@@ -4203,6 +4238,8 @@ static int handle_options(struct tracecmd_input *handle)
 				goto out;
 			break;
 		case TRACECMD_OPTION_TRACECLOCK:
+			if (size == 0)
+				break;
 			tracecmd_parse_trace_clock(handle, buf, size);
 			if (!handle->ts2secs)
 				handle->use_trace_clock = true;
@@ -4234,8 +4271,6 @@ static int handle_options(struct tracecmd_input *handle)
 				trace_pid_map_load(handle, buf);
 			break;
 		case TRACECMD_OPTION_TRACEID:
-			if (size < 8)
-				break;
 			handle->trace_id = tep_read_number(handle->pevent,
 							   buf, 8);
 			break;
@@ -4243,7 +4278,7 @@ static int handle_options(struct tracecmd_input *handle)
 			trace_guest_load(handle, buf, size);
 			break;
 		case TRACECMD_OPTION_TSC2NSEC:
-			if (size < 16 || (handle->flags & TRACECMD_FL_RAW_TS))
+			if ((handle->flags & TRACECMD_FL_RAW_TS))
 				break;
 			handle->tsc_calc.mult = tep_read_number(handle->pevent,
 								buf, 4);
@@ -4274,8 +4309,6 @@ static int handle_options(struct tracecmd_input *handle)
 		case TRACECMD_OPTION_CMDLINES:
 		case TRACECMD_OPTION_BTF_FILE:
 		case TRACECMD_OPTION_MODULES_FILE:
-			if (size < 8)
-				break;
 			section_add_or_update(handle, option, -1,
 					      tep_read_number(handle->pevent, buf, 8), 0);
 			break;
-- 
2.56.1

