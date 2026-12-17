Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528175;
	b=Baw5+cK4S+iQcGz1/Mte+QIlpk9OP5I73Y3dabvNdf0uYNdJ7DKLcuffsDEJy5liqRWE
	 UYkIoJRtrDbCfto0QJicb9MyitTOdWfT5A+WL7d1H8XeOjwVaG0/XRTcvVwZeFq2BeAFC
	 pmFfbro9dUXSvZvTSufTRbGmj+ADjLQsISv+snoPlUTrvIV1Y/+vUTzXjaDqRmc9hD4Vp
	 WGwdQdcnBqo/q/gMU99oP8MS+Hrx4Sp34WEzYg4jOhddHYLtoTen2kvzS5fGKHFSdBdXR
	 IxJLwGU0lUHzglYeSpI+Jpz3CFCrTluFrW2gRdsxq0FcvWhAwfAAQT8w91UzY8jD63Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528175;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=0DPXEy3I+5a3aHZrjSogAFYgdUYL3EpAW703zlupb0I=;
	b=vDYEbTjhfHM7UWmLzmIR9roJz2lUx3ttQSuKo5rk94DFnnnFqC7hZFotE4456K0HIEgA
	 HCkY4hZte9HRKY/i+6HxD3BwkcwO164bMQ+uFrLfggOB7nEhtTqr90Scz6CQbl0e9uSV7
	 XwYcMlBLBJnMmwWv4g9YwuohYinK8QCFk+tC8W1+Bik3vZ1OyVZjKk/NdWOoZPyFmw+v2
	 p95EYtnUqNAyeWBWRKSkFNn3y1X4KfChbEF5JuD4D8jTR1XcCDdmrA4aMyLPvQOK3oQVG
	 rM5CvtrMd++wSYw2ncrhHZ2TJbsm1d6u/uhaMMQRGBqQ86o14Ta4wShMCHE23AslBjw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=a14GDEtf;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 6C2F1606A684
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:54 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 6C2F1606A684
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=a14GDEtf
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528173;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=0DPXEy3I+5a3aHZrjSogAFYgdUYL3EpAW703zlupb0I=;
	b=a14GDEtfIwkKMvdp1QV/KXyUgRjQBcw3KPoLd4gRqPa6PdhZ6gzC7covRpYD/oPJjHURty
	8DDCgkYGYtP32nbDVy7Wui0J9WAmTeeNtViiG9LDNz4X8UlQ2tzMFznOTp0syL3ZALKVYh
	Da17CU8x9/QrKuf3z20qURWmKH79reA=
Received: from mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-447-NE_p7Cl0Msy6tI29v03BPQ-1; Thu,
 17 Dec 2026 17:22:51 +0000
X-MC-Unique: NE_p7Cl0Msy6tI29v03BPQ-1
X-Mimecast-MFC-AGG-ID: NE_p7Cl0Msy6tI29v03BPQ_1797528170
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 79AFE195609F;
	Thu, 17 Dec 2026 17:22:50 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 7E6EB30000E7;
	Thu, 17 Dec 2026 17:22:49 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 38/40] trace-cmd dump: Prevent out-of-bound write in dump_option_int()/_xlong()
Date: Thu, 17 Dec 2026 18:21:52 +0100
Message-ID: <20261217172154.749973-39-jmarchan@redhat.com>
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

In dump_option_int() size bytes are wrote to an int without any check.
The same issue is happening in dump_option_xlong(). We could simply
reject size that isn't 4 or 8, but that wouldn't be forward
compatible.

Check that size >= 4 (resp. 8), read 4 bytes (resp. 8 bytes) in
dump_option_int() (resp. dump_option_xlong()) and then lseek to the
next option if needed.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 tracecmd/trace-dump.c | 12 ++++++++++--
 1 file changed, 10 insertions(+), 2 deletions(-)

diff --git a/tracecmd/trace-dump.c b/tracecmd/trace-dump.c
index ad044e41..d187befa 100644
--- a/tracecmd/trace-dump.c
+++ b/tracecmd/trace-dump.c
@@ -572,7 +572,11 @@ static void dump_option_int(int fd, size_t size, char *desc)
 	int val;
 
 	do_print(OPTIONS, "\t\t[Option %s, %zu bytes]\n", desc, size);
-	read_file_number(fd, &val, size);
+	if (size < 4)
+		die("option too small");
+	read_file_number(fd, &val, 4);
+	if (size > 4)
+		do_lseek(fd, size - 4, SEEK_CUR);
 	do_print(OPTIONS, "%d\n", val);
 }
 
@@ -581,7 +585,11 @@ static void dump_option_xlong(int fd, size_t size, char *desc)
 	long long val;
 
 	do_print(OPTIONS, "\t\t[Option %s, %zu bytes]\n", desc, size);
-	read_file_number(fd, &val, size);
+	if (size < 8)
+		die("option too small");
+	read_file_number(fd, &val, 8);
+	if (size > 8)
+		do_lseek(fd, size - 8, SEEK_CUR);
 	do_print(OPTIONS, "0x%llX\n", val);
 }
 
-- 
2.56.1

