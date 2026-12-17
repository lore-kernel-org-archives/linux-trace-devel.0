Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528154;
	b=H7OYKadbYisaJZKxGePXPdEV3l4uGxRzXNN+qycSuMugu2Gnn+Qwm/e84j2XGcxRtmv5
	 ectky5ApegcqbMqGdUOEzH0NN+rNEMyqLojWrIeNyPRecMhvLYLGh1Vm3O5x1O5ikQMWp
	 nYbeGgCQVK7Of1Z1j8bQSiU+aA+uuKT5nUMZjAF7kTqCLEYFa9IuboiOkoyDVLmHIbyXQ
	 LHd2XHpnqv2gtbDNGocr7RnamFujzBPNEdGIEI8cdiCALU7KrcBUmtC2AlzdZ3js4FsGG
	 F6Fik4+VJiyI6cL61YRD4nX7BwWDME4beqHcuLA2MiwsyXxwp+MXIs9jY3ej8k0aBww==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528154;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=jtYK5ATGo+3qtx1iaCs+q1sNikCP1Povdmak8FC4auE=;
	b=b51a1dAe08kkBgP/8re8oZ8JfzabuU9Y3CGUz/TiUYuU12YwSmeVOha/d29YKGR1xFNo
	 XEzk+6BcWu0qLBVSmjN0WY5U3LutoEp1cTo1CD4Y4/nwK7YbFybKysBxPo6ix1eDrJE9q
	 voejjVTmrosTQ/AIZ4m+PJatQ75zhXu80w7Vtc8AIyza+VfPiDftdfIoYmhKdn9AeKd2B
	 jXKjl3gjoARtHFmygCBUnpY/JZv5/OjHRovXxjkXlQ/+QZSR83iZEleP1SP3Zmoelkjug
	 wdpfLf2iPKivAeAlIJClV+qxjTXxaqCaPk70Ab558ZMGpvOkWcqCUd24h7xt+1kZAvQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=bHp4TAOW;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 2EB04606A68B
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:33 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 2EB04606A68B
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=bHp4TAOW
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528153;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=jtYK5ATGo+3qtx1iaCs+q1sNikCP1Povdmak8FC4auE=;
	b=bHp4TAOWqeEl4eOGoe336Oj4hg5HiUhvLnQ4coerlBTT7n3bvLdc5ea/+V24cYmmk0dM5w
	kjM2/5jQXRb9qm8gqMHE5xbuAdBH+IM+LcuQHh08v8G1khGIezMEgzdw/+cgPGsNQsIdE4
	fGJ/wg0UH/5yp0kcpq6EPeSyCAZ7ghQ=
Received: from mx-prod-mc-05.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-492-DrgZWjQpOVONsmh-xvAFkA-1; Thu,
 17 Dec 2026 17:22:31 +0000
X-MC-Unique: DrgZWjQpOVONsmh-xvAFkA-1
X-Mimecast-MFC-AGG-ID: DrgZWjQpOVONsmh-xvAFkA_1797528150
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-05.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 0823719560B7;
	Thu, 17 Dec 2026 17:22:30 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 0B92130000E7;
	Thu, 17 Dec 2026 17:22:28 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 23/40] trace-cmd: libtracecmd: Define a formal limit for the number of CPUs
Date: Thu, 17 Dec 2026 18:21:37 +0100
Message-ID: <20261217172154.749973-24-jmarchan@redhat.com>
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

There is already a 32768 CPU max limit for cpumask. Use that same
limit and enforce it in the input code too. This can prevent
signedness related out-of-bound access in trace_guest_load() and
handle_buffer_option().

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-input.c    | 10 ++++++++++
 tracecmd/include/trace-local.h |  2 ++
 tracecmd/trace-record.c        |  5 +++--
 3 files changed, 15 insertions(+), 2 deletions(-)

diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index 58078de9..18edbc6e 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -3739,6 +3739,8 @@ static int trace_guest_load(struct tracecmd_input *handle, char *buf, size_t siz
 	size -= sizeof(long long);
 
 	guest->vcpu_count = tep_read_number(handle->pevent, buf, sizeof(int));
+	if (guest->vcpu_count > TRACECMD_MAX_CPUS || guest->vcpu_count < 0)
+		goto error;
 	buf += sizeof(int);
 	size -= sizeof(int);
 
@@ -4025,12 +4027,16 @@ static int handle_buffer_option(struct tracecmd_input *handle,
 		buff->cpus = tmp;
 		if (!buff->cpus)
 			return 0;
+		if (buff->cpus > TRACECMD_MAX_CPUS)
+			return -1;
 		cpu_data = calloc(buff->cpus, sizeof(*cpu_data));
 		if (!cpu_data)
 			return -1;
 		for (i = 0; i < buff->cpus; i++) {
 			if (save_read_number(handle->pevent, data, &size, &rsize, 4, &tmp))
 				goto fail;
+			if (tmp > TRACECMD_MAX_CPUS)
+				goto fail;
 			if ((long long)tmp > max_cpu)
 				max_cpu = tmp;
 			cpu_data[i].cpu = tmp;
@@ -4258,6 +4264,10 @@ static int handle_options(struct tracecmd_input *handle)
 		case TRACECMD_OPTION_CPUCOUNT:
 			cpus = *(int *)buf;
 			handle->cpus = tep_read_number(handle->pevent, &cpus, 4);
+			if (handle->cpus < 0 || handle->cpus > TRACECMD_MAX_CPUS) {
+				ret = -EINVAL;
+				goto out;
+			}
 			if (handle->cpus > handle->max_cpu)
 				handle->max_cpu = handle->cpus;
 			tep_set_cpus(handle->pevent, handle->cpus);
diff --git a/tracecmd/include/trace-local.h b/tracecmd/include/trace-local.h
index 32c5c5a3..21ef9186 100644
--- a/tracecmd/include/trace-local.h
+++ b/tracecmd/include/trace-local.h
@@ -18,6 +18,8 @@
 #include "event-utils.h"
 
 #define TRACE_AGENT_DEFAULT_PORT	823
+/* Don't expect more than 32768 CPUS */
+#define TRACECMD_MAX_CPUS		0x8000
 
 #define DEFAULT_INPUT_FILE	"trace.dat"
 #define GUEST_PIPE_NAME		"trace-pipe-cpu"
diff --git a/tracecmd/trace-record.c b/tracecmd/trace-record.c
index b87d869f..d1566cdc 100644
--- a/tracecmd/trace-record.c
+++ b/tracecmd/trace-record.c
@@ -2906,7 +2906,7 @@ static void update_pid_event_filters(struct buffer_instance *instance)
 	update_event_filters(instance);
 }
 
-#define MASK_STR_MAX 4096 /* Don't expect more than 32768 CPUS */
+#define MASK_STR_MAX (TRACECMD_MAX_CPUS >> 3)
 
 static char *alloc_mask_from_hex(struct buffer_instance *instance, const char *str)
 {
@@ -2923,7 +2923,8 @@ static char *alloc_mask_from_hex(struct buffer_instance *instance, const char *s
 			die("can't allocate cpumask");
 
 		if (bytes > (MASK_STR_MAX-1)) {
-			warning("cpumask can't handle more than 32768 CPUS!");
+			warning("cpumask can't handle more than %i CPUS!",
+				TRACECMD_MAX_CPUS);
 			bytes = MASK_STR_MAX-1;
 		}
 
-- 
2.56.1

