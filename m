Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528136;
	b=efVJcMIcyG+XSdA8ep0pBU5xKUNRuVQ+S8NCEL7KVKtTAbXhFahc6iDv1Pduh6t4h+V5
	 zjxebqbaycQmbhSIKaoScY+BJ5y1iZbDXmYi3NZycg3aOSC6rWDq1cYXQKWRMwMT29Qtq
	 ln2dvZ9ux/9u6f3T0qHDTIrMQ1UArXPG0vhnf9Gzf/7zzA5wMBBrud/4ZtK6Xp65lVmYL
	 z7/Oh8nMyKpkzEXgnxgjoGtDzv5IGUuLN0FAFCpdl3PuggH99v5VXM+0YU4Wv+Z4LVQMO
	 lhmfzG4/VgHhLqY9GyVowcx3i93Qi3u0Yts6dYQGbGyJYlhlQ57sqSmaPL+qwYyP3Sw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528136;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=8eMlI2roOZzunYAOZhkU29TGVvj/dj9RQUJPnrGf0tA=;
	b=Rd9NlKnmWyEfK3PujhO/CzTwFWhAlCUgPHqH6R+I1pcNdnnBGLbCCRudWXb5p7yNp6Hu
	 IJr77bxOw7HPutoMhF8N3Ogdfejk5iIf64DDwiy4FRcxLYB+YrUQFFEttFlvHg1w2/XlQ
	 mp5MXOuarut89qugCKnuMcQMCFMlz+4b171jaeOt4At962WFNl9foq9PeGID39PkjiNp3
	 EzSyg/yVPRHd4dzEsj601XkNHrCYuixDaD/BnrL5BoMobsk0atweeE4212ip8ekbyBjn5
	 Do8pSSMeSfmDx2gMgzivmiKVe5+/Z/flxD+P14JOAQcIkLTT9d8scAaMi3UmmFgKSMw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=SFrbVzy3;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id B6CCD606A33D
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:12 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org B6CCD606A33D
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=SFrbVzy3
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528131;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=8eMlI2roOZzunYAOZhkU29TGVvj/dj9RQUJPnrGf0tA=;
	b=SFrbVzy35m6Wy6c1jOCgGJvDunbY9Khr/xDSx3Y4URNuw+X67wP2OLdbKxku/blcpPlU+J
	odNKzOBKA/wt5vtZSju8ngkGvVy19yM1+rmzZgrveMAzswlwT1t7s3NYmed6zBkG9kDE+R
	TWewl4QhQgjrECHcuslHH3+xIzek0tk=
Received: from mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-652-PFEkLUn3OwSCHol7ZD3hMA-1; Thu,
 17 Dec 2026 17:22:09 +0000
X-MC-Unique: PFEkLUn3OwSCHol7ZD3hMA-1
X-Mimecast-MFC-AGG-ID: PFEkLUn3OwSCHol7ZD3hMA_1797528128
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id B77041800354;
	Thu, 17 Dec 2026 17:22:08 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id BB3573000F09;
	Thu, 17 Dec 2026 17:22:07 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 08/40] libtracecmd: Limit funcgraph depth to prevent DoS
Date: Thu, 17 Dec 2026 18:21:22 +0100
Message-ID: <20261217172154.749973-9-jmarchan@redhat.com>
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

Add TRACE_GRAPH_MAX_DEPTH (1024) to limit indentation loop iterations
in funcgraph formatting. Without this limit, malicious trace files with
large depth values can cause excessive CPU consumption.

The depth field from funcgraph_entry and funcgraph_exit events is now
clipped before being used in indentation loops in:
- print_graph_entry_leaf()
- print_graph_nested()
- fgraph_ret_handler()

This prevents a DoS attack where crafted depth values could cause a
huge number of iterations per event.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-ftrace.c | 13 +++++++++++++
 1 file changed, 13 insertions(+)

diff --git a/lib/trace-cmd/trace-ftrace.c b/lib/trace-cmd/trace-ftrace.c
index 069ed51b..de1dc27d 100644
--- a/lib/trace-cmd/trace-ftrace.c
+++ b/lib/trace-cmd/trace-ftrace.c
@@ -104,6 +104,7 @@ static int function_handler(struct trace_seq *s, struct tep_record *record,
 }
 
 #define TRACE_GRAPH_INDENT		2
+#define TRACE_GRAPH_MAX_DEPTH		1024
 
 static struct tep_record *
 get_return_for_leaf(struct trace_seq *s, int cpu, int cur_pid,
@@ -274,6 +275,10 @@ print_graph_entry_leaf(struct trace_seq *s,
 	if (tep_get_field_val(s, event, "depth", record, &depth, 1))
 		return trace_seq_putc(s, '!');
 
+	/* Limit depth to prevent DoS attack */
+	if (depth > TRACE_GRAPH_MAX_DEPTH)
+		depth = TRACE_GRAPH_MAX_DEPTH;
+
 	/* Function */
 	for (i = 0; i < (int)(depth * TRACE_GRAPH_INDENT); i++)
 		trace_seq_putc(s, ' ');
@@ -335,6 +340,10 @@ static int print_graph_nested(struct trace_seq *s,
 	if (tep_get_field_val(s, event, "depth", record, &depth, 1))
 		return trace_seq_putc(s, '!');
 
+	/* Limit depth to prevent DoS attack */
+	if (depth > TRACE_GRAPH_MAX_DEPTH)
+		depth = TRACE_GRAPH_MAX_DEPTH;
+
 	/* In case this is a retaddr event */
 	if (!tep_get_field_val(s, event, "retaddr", record, &val, 0)) {
 		retfunc = tep_find_function(pevent, val);
@@ -453,6 +462,10 @@ fgraph_ret_handler(struct trace_seq *s, struct tep_record *record,
 	if (tep_get_field_val(s, event, "depth", record, &depth, 1))
 		return trace_seq_putc(s, '!');
 
+	/* Limit depth to prevent DoS attack */
+	if (depth > TRACE_GRAPH_MAX_DEPTH)
+		depth = TRACE_GRAPH_MAX_DEPTH;
+
 	/* Function */
 	for (i = 0; i < (int)(depth * TRACE_GRAPH_INDENT); i++)
 		trace_seq_putc(s, ' ');
-- 
2.56.1

