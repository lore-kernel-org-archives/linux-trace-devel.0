Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528165;
	b=YSX1lKiD8laC3E0mt9f3k/fMfS2ey10qK0rcd2fY5QnsrDmJcHJYEOXKLcNVv5lkmTVR
	 0Ep5uvPfxOzFkYfRQOvN9DpccV2tvTy4x6rmw1XfARAxI3YrfoGv9Ft8BafCfAJGHULoQ
	 SECU/wFr5j//GmozqdSJfKiHBdzgrdwhB7z8CxTe5Jf9vp0/N9ACU4JFxX66iCP+G6Cez
	 WD4cDUWZik8q+OuOYYF/hEaTpW4p+KHbKy6iFrOVMeVlsLPyVjn6Wk5kqJjaT9WO/5oFo
	 yn+63EH1QT6urMi479B4LoFQQLz6wxwFHp2QQuJTmXM2wrnxfBNsv3yp7bMBA+vc1Ag==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528165;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=ubXHOipTOepv4ikk0kapvM6sNM9WT1RBL1N5meckVFs=;
	b=NF87x5XIzalNxkrJMwGLzjfdYnDCEAEhE7LgYHu5okrZgFRQZ3VkIPwNjJW5PEjbIRNX
	 QF7lDCHwc/zuNPZW8mtA+63/4r1WXNoawPAP+ZBtDjl3QSUmkTuyDd2U8Owmp1Yo7CsnI
	 L7kpTgQVQaQB5wDSDnqNfvMT2QJtRT7C4ZqvFxPhAuxwjIJPT89dMPNUzPWn7jtkg5VLL
	 XDDsRJtBgZ3b4RlChiYD4hb8t5RKXemxjh0nIwTInhasvyuRspAJMXq/FRM4IMBOf+ZMg
	 rNQ9+se9bIktDjccoyizRfM8iTO+4OOkaC5yIO+GFd/ePWLDBlJ2V8su5PhWK6dJAMw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=EhbzcrKW;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id EC7EB606A688
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:42 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org EC7EB606A688
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=EhbzcrKW
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528162;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=ubXHOipTOepv4ikk0kapvM6sNM9WT1RBL1N5meckVFs=;
	b=EhbzcrKWejhOsu+H+fiQLiAcnSvZCpXQF3NiHSLPd07++2CZ6e2kfxUH9GT2eZ+sGv6g05
	YLd6XP3gVv9fC/KYHFOhcC7ojCvHj9vwVr/EshPN2kkwsxG3luTI7t7ejOSyfVQjqv9C+Z
	CAyPZ3c0CdVvl7PaXPTKFUCDcFRxvUA=
Received: from mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-692-b00tNrf4OXOWYfcW5npqHA-1; Thu,
 17 Dec 2026 17:22:37 +0000
X-MC-Unique: b00tNrf4OXOWYfcW5npqHA-1
X-Mimecast-MFC-AGG-ID: b00tNrf4OXOWYfcW5npqHA_1797528157
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id DF98D18004FE;
	Thu, 17 Dec 2026 17:22:36 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id DA28830000E7;
	Thu, 17 Dec 2026 17:22:35 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 28/40] libtracecmd: Prevent misalign write access in make_trace_req_protos()
Date: Thu, 17 Dec 2026 18:21:42 +0100
Message-ID: <20261217172154.749973-29-jmarchan@redhat.com>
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

ASAN warns about misaligned store in make_trace_req_protos(). The
issue is we copying an unsigned int to char * pointer which is not
garanted to be properly aligned with an (nsigned int *) cast.

Use memcpy() instead.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-msg.c | 7 +++++--
 1 file changed, 5 insertions(+), 2 deletions(-)

diff --git a/lib/trace-cmd/trace-msg.c b/lib/trace-cmd/trace-msg.c
index 1abfbba8..a4efc847 100644
--- a/lib/trace-cmd/trace-msg.c
+++ b/lib/trace-cmd/trace-msg.c
@@ -1077,6 +1077,7 @@ static int make_trace_req_protos(char **buf, int *size,
 {
 	int protos_size = 1;
 	size_t buf_size;
+	unsigned int tmp;
 	char **names;
 	char *nbuf;
 	char *p;
@@ -1095,9 +1096,11 @@ static int make_trace_req_protos(char **buf, int *size,
 	p = nbuf + *size;
 	memset(p, 0, buf_size);
 
-	*(unsigned int *)p = htonl(TRACE_REQUEST_TSYNC_PROTOS);
+	tmp = htonl(TRACE_REQUEST_TSYNC_PROTOS);
+	memcpy(p, &tmp, sizeof(tmp));
 	p += sizeof(int);
-	*(unsigned int *)p = htonl(protos_size);
+	tmp = htonl(protos_size);
+	memcpy(p, &tmp, sizeof(tmp));
 	p += sizeof(int);
 
 	names = protos->names;
-- 
2.56.1

