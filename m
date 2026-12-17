Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528167;
	b=XelUGF21B7KIRB5h4BOMiW3vS73KrwbZKX23cUyA3hmoYtO6CXw+Jj86lN8qCm19E8P0
	 SIT8+JC10NK8PbOfEjObAv9pMPvMAovZenG35R5DW4eGk0vf+drSsPGFNOtsZg4hwBdTW
	 +zjDaPzQwrJEVqxfwtv5gvr5hh4OBxSmMVWR8KuP5HG+oC7n67Ba+ZvGXluH7erJw/nym
	 lsZjNKSYouIZYQK+jn34WpUEId8//DHFT8IWOULhXPchKY3NH+vYWpUm5m2c3hhDtL/VJ
	 az0yCZu8WAnbDl+Q9LUpivr3POfLM6GXQpZ1Hoz7xL0pteDvNYy8iHBE4m4OR0IYp6w==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528167;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=4sj+KD+Je/b0hCKtrIr+ExZ4BPQSC5VNcragqLBL1VI=;
	b=Dy+NmEe+qc+R1O4fNHhKyUCMdWjbQRhVWqNZvA7IfWhZUdNBzUmKwAzfgYUlpuekyuEo
	 tkQ9aFObtBkfhzn0p1rFG3pvKmHAl8JHJGFEcW9Ln/SAmTCUP1JzPs1rj4uM4AkFC7+TS
	 h2ws4OHu0IJUiTFH0czwV2CyaMrTcPZOBlR8AvTFu6vwhCD5hl37M+NWgoZybIhvSafjz
	 BdFJQqXa+mkXgKNLSBKA+amYk2BtarB4xZGG/V+vTkXvCBoIVFjd0/rU4dKlKg1MweWA6
	 8kuqE1P57RzawPHCLYf/OUV8glsEgQqvVCH6OXV1OJpWoaQj13W/VlCf/t/1Dz3BaJA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=bG2jZ2iI;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 6760E606A687
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:44 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 6760E606A687
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=bG2jZ2iI
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528163;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=4sj+KD+Je/b0hCKtrIr+ExZ4BPQSC5VNcragqLBL1VI=;
	b=bG2jZ2iIdcOFLWmGlSkFdb0u9tn438af+7HIdAcC/UtwJAAVV79CF2bfWDUD2QJt+EwKM1
	AKVf1eulsTLskLb9JrmVVC6FD7KAeHp7GUchsgnQV/WkwbKie3Hpg6J7RyNBUU2OEeTjAp
	ytG80Z3v+MMQ9OxGRPT36CCyqLuFmQ8=
Received: from mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-413-3JJ389jZPF2_2eQfcGSwYQ-1; Thu,
 17 Dec 2026 17:22:39 +0000
X-MC-Unique: 3JJ389jZPF2_2eQfcGSwYQ-1
X-Mimecast-MFC-AGG-ID: 3JJ389jZPF2_2eQfcGSwYQ_1797528158
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 418C21965631;
	Thu, 17 Dec 2026 17:22:38 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 4433630000E7;
	Thu, 17 Dec 2026 17:22:37 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 29/40] libtracecmd: Prevent misaligned read memory access in the message code
Date: Thu, 17 Dec 2026 18:21:43 +0100
Message-ID: <20261217172154.749973-30-jmarchan@redhat.com>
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

ASAN warns about misaligned load access in msg_recv_trace_req_proxy()
The issue is that we simply cast a char * as (unsigned int *) and
dereference it to pass as argument to ntohl().

Use memcpy() instead to first properly copy the data in a unsigned int
that can be passed to ntohl(). Fix same issue in get_trace_req_args()
too.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-msg.c | 11 +++++++----
 1 file changed, 7 insertions(+), 4 deletions(-)

diff --git a/lib/trace-cmd/trace-msg.c b/lib/trace-cmd/trace-msg.c
index a4efc847..332fee80 100644
--- a/lib/trace-cmd/trace-msg.c
+++ b/lib/trace-cmd/trace-msg.c
@@ -1265,7 +1265,8 @@ static int get_trace_req_args(char *buf, int length, int *argc, char ***argv)
 		goto out;
 	}
 
-	nr_args = ntohl(*(unsigned int *)buf);
+	memcpy(&nr_args, buf, sizeof(nr_args));
+	nr_args = ntohl(nr_args);
 	buf += sizeof(int);
 	length -= sizeof(int);
 
@@ -1313,7 +1314,7 @@ static int msg_recv_trace_req_proxy(struct tracecmd_msg_handle *msg_handle,
 {
 	struct tracecmd_msg msg;
 	unsigned int param_id;
-	int param_length;
+	unsigned int param_length;
 	ssize_t buf_len;
 	char *p;
 	int ret;
@@ -1346,10 +1347,12 @@ static int msg_recv_trace_req_proxy(struct tracecmd_msg_handle *msg_handle,
 	*trace_id = ntohll(msg.trace_req.trace_id);
 	p = msg.buf;
 	while (buf_len > 2 * sizeof(int)) {
-		param_id = ntohl(*((unsigned int *)p));
+		memcpy(&param_id, p, sizeof(param_id));
+		param_id = ntohl(param_id);
 		p += sizeof(int);
 		buf_len -= sizeof(int);
-		param_length = ntohl(*((unsigned int *)p));
+		memcpy(&param_length, p, sizeof(param_length));
+		param_length = ntohl(param_length);
 		p += sizeof(int);
 		buf_len -= sizeof(int);
 		if (buf_len < param_length)
-- 
2.56.1

