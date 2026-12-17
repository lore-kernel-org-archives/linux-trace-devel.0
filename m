Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528140;
	b=BG+WBU3/d5gV/OOFecyIK//Z20ldu/7zf9rYA+R0US279X4N0eH+iavefte7B8NpF9r7
	 qu/vPSPqvLL1pQkrMqhVdV6LCP1hpgpxBK/NLMBX8b6PlHH1pBDowpOKzRRg3whIIG81t
	 Kic7fKhUJZNVJYreWIQzGR6toMHMVM2ZHl4qUgwA88hrUKpbrD3nnPVFhuC9lAW2S67iD
	 3Gvp1e8e7HcTugdy5KLHIvR2pTM4p52Uj1wl7bOcu8+DrMzNC7Dy3SnoU7YHDb82pAhjL
	 AFjsW8LAagvcHXFRmOJXqJ26niDPCCCtJ1OxzyLMIch7YS91RShtFdHvEl8o40Qwx/g==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528140;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=U7YoXb9dsu4UG49CK007chz/ubU0iJUS853uoQHzstI=;
	b=KHCPt8mOC4KfyyQSywfLYUi9JSS6wsps9iMLEq/YJ5WW/iP02CbKyueJavKwvcRW3JBV
	 izmV6EiXtVdqZMvf/nUEwgN/aeE8u5bZOiz4ZVlXeL/RPUqiP8mkCbqbONym0ZzSaTD+D
	 IeVDKqiK5gfpMrTY3EQqb46e+hoF3dgzEBIDtv3uEc+ZPMiWsC1n1nFnQMlKWHiN+5dij
	 gVQWeb0DS5Oyac27KpIrgjjoDCERUdUxhUicbe8rHaU9QIsIFgdqLiIVpMl1VQt/KRzKQ
	 KSISSwLi4LNxFmqq9N0BaK1SVNPtTYUEZ7PGyejht/vu5ZkUpJEco1Nkgfn3kRPUaIg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=UeQqWEAQ;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 495B5606A680
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:19 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 495B5606A680
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=UeQqWEAQ
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528138;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=U7YoXb9dsu4UG49CK007chz/ubU0iJUS853uoQHzstI=;
	b=UeQqWEAQDhlpHUiSk3PLgfGfKGqIXlHeK5NMFLAuEdh8JR8DtxSTPPdgKJ44j7Ia+3eK6C
	ZW7QT8xXXbb1ikUjc5yOQCWN3HDS+cUum2pGfbb4/hhD7xHgGlPh6SyfL+mpJze/4rP9jf
	xzcsZZ7UDpWuxy1ZAKhYiAGdzOIKTgg=
Received: from mx-prod-mc-05.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-362-2HNBDiFoM_WaqygGoEjQhQ-1; Thu,
 17 Dec 2026 17:22:14 +0000
X-MC-Unique: 2HNBDiFoM_WaqygGoEjQhQ-1
X-Mimecast-MFC-AGG-ID: 2HNBDiFoM_WaqygGoEjQhQ_1797528133
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-05.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 12CF219560A6;
	Thu, 17 Dec 2026 17:22:13 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 0C0403001076;
	Thu, 17 Dec 2026 17:22:11 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 11/40] trace-cmd record: Use const pointer in add_arg()
Date: Thu, 17 Dec 2026 18:21:25 +0100
Message-ID: <20261217172154.749973-12-jmarchan@redhat.com>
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

The opts argument of add_arg() has a const qualifier. It shouldn't be
assigned to a non-const pointer.

Add the const qualifier to the ptr variable. This prevents a compiler
warning.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 tracecmd/trace-record.c | 3 ++-
 1 file changed, 2 insertions(+), 1 deletion(-)

diff --git a/tracecmd/trace-record.c b/tracecmd/trace-record.c
index 3a6e4759..383938b2 100644
--- a/tracecmd/trace-record.c
+++ b/tracecmd/trace-record.c
@@ -6284,7 +6284,8 @@ static void add_arg(struct buffer_instance *instance,
 		    int c, const char *opts,
 		    struct option *long_options, char *optarg)
 {
-	char *ptr, *arg;
+	const char *ptr;
+	char *arg;
 	int i, ret;
 
 	/* Short or long arg */
-- 
2.56.1

