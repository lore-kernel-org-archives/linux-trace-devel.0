Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528173;
	b=dZGxOEQo/rU1PIUk8HvqNNTqYf58bzU4p3WVDda/YubJt+dqm5suwx3jPeJFku9y5JH9
	 5JQrymf39Wp9/1sxA/uMBxEskkmr7UwkikmYQDkCqjsok/h4T0Ou9NHLsCoKZE8XNZv9q
	 sPHSa3/op9kLDyeo7Ox+TszcsvLuQ2Y79uvZTKq8uiqlQHcI+/VKCTeGR4VZEjP4vmfBu
	 8mhPhczV2EnfxxzIpgugWu6mWc5bWOC+/vR9xXtCjFGXrdL8tIg9h1lWeOHVawZ07vAk2
	 WSu70d1a1HVpmXYAkPJ1IJPUqPXuF+H9ONAtZuYnEWUzM+8wM3qZFTtNsvJ4X4jqlgA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528173;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=kUrmBYd2hevNO5E4TV1+zolf/OU5tEDma/Ia7ijZiOY=;
	b=B0xw/7hOv6H4F6w7VmGm7UUHRxW+1fqiL+hdO+DRH0UtolEQuEzijLV7HujHyU3Mhe1l
	 6aRTdAg3o5gRvILNI8EvtYEuYYauFKmidGSsL0+rgTDCPfT4HTohue48yE+fVsZefV2Bm
	 H68xpEXPmm4L/Ygvv1F3Dh0nNb/rl2Z3hUuKiyO178tXtbi669bXualcOkDmnmRbNIr/1
	 1fGFPFjXKfQ+LrQK+54sztG6u0arwEsWywJVi3Wf3rV+zwI/Fohe5+E2yTWdpLp2PG0st
	 rZUEtXdjqH19Y9w4S5oUdb3G5I9nc41nxO2GBdfmjJLEZYSgoX9fjp9ItZ65fAS0+iw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=ZlnIoXDG;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 4DBD6606A33F
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:52 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 4DBD6606A33F
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=ZlnIoXDG
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528171;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=kUrmBYd2hevNO5E4TV1+zolf/OU5tEDma/Ia7ijZiOY=;
	b=ZlnIoXDGc4bLX6UtKMeZ60vk2TOGfdCfZpQukcDjFZy2BuGjTgr916atDDVvdHLF2gxnrE
	CzgPT3WjIB/AXPL9jH3D35UfgZCMHEWeKlzECL2KFJXIH1Q/ds6R/xDf4V+AfcyOOYtWXN
	Afwzx2c5Hi9tZWSAJWO9XNRiLC+U9+M=
Received: from mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-688-lMwqr_82O-WfDE6SiOvopA-1; Thu,
 17 Dec 2026 17:22:47 +0000
X-MC-Unique: lMwqr_82O-WfDE6SiOvopA-1
X-Mimecast-MFC-AGG-ID: lMwqr_82O-WfDE6SiOvopA_1797528166
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 677621800495;
	Thu, 17 Dec 2026 17:22:46 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 6BB0A30000E7;
	Thu, 17 Dec 2026 17:22:45 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 35/40] trace-cmd record: Fix cpu mask -1
Date: Thu, 17 Dec 2026 18:21:49 +0100
Message-ID: <20261217172154.749973-36-jmarchan@redhat.com>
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

The alloc_mask_from_hex() function is broken in multiple places when
it porcesses a "-1" argument. First a character if the mask represent
up to 4 cpus, not 8. So MASK_STR_MAX is too small and the processing
of cpu 8 by 8 is broken.

Then when cpu_count is a multiple of 8, last is zero and '0' is
written in the mask when 'f' is expected.

There is an off-by-one error when the null character is written.

Fix MASK_STR_MAX. Process the cpus 4 by 4 (nibble) instead of 8 by 8
(byte). Fix the calculation of last. Fix the off-by-one error

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 tracecmd/trace-record.c | 14 +++++++-------
 1 file changed, 7 insertions(+), 7 deletions(-)

diff --git a/tracecmd/trace-record.c b/tracecmd/trace-record.c
index 79a00b74..b64e6b6a 100644
--- a/tracecmd/trace-record.c
+++ b/tracecmd/trace-record.c
@@ -2908,7 +2908,7 @@ static void update_pid_event_filters(struct buffer_instance *instance)
 	update_event_filters(instance);
 }
 
-#define MASK_STR_MAX (TRACECMD_MAX_CPUS >> 3)
+#define MASK_STR_MAX (TRACECMD_MAX_CPUS >> 2)
 
 static char *alloc_mask_from_hex(struct buffer_instance *instance, const char *str)
 {
@@ -2916,26 +2916,26 @@ static char *alloc_mask_from_hex(struct buffer_instance *instance, const char *s
 
 	if (strcmp(str, "-1") == 0) {
 		/* set all CPUs */
-		int bytes = (instance->cpu_count + 7) / 8;
-		int last = instance->cpu_count % 8;
+		int nibbles = (instance->cpu_count + 3) / 4;
+		int last = (instance->cpu_count - 1) % 4 + 1;
 		int i;
 
 		cpumask = malloc(MASK_STR_MAX);
 		if (!cpumask)
 			die("can't allocate cpumask");
 
-		if (bytes > (MASK_STR_MAX-1)) {
+		if (nibbles > (MASK_STR_MAX-1)) {
 			warning("cpumask can't handle more than %i CPUS!",
 				TRACECMD_MAX_CPUS);
-			bytes = MASK_STR_MAX-1;
+			nibbles = MASK_STR_MAX-1;
 		}
 
 		sprintf(cpumask, "%x", (1 << last) - 1);
 
-		for (i = 1; i < bytes; i++)
+		for (i = 1; i < nibbles; i++)
 			cpumask[i] = 'f';
 
-		cpumask[i+1] = 0;
+		cpumask[nibbles] = 0;
 	} else {
 		cpumask = strdup(str);
 		if (!cpumask)
-- 
2.56.1

