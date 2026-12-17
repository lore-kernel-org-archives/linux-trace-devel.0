Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528159;
	b=fck/NzOMaP2qK88twgvabup7G7ylZz9ubPZymdgKiQKq73/agziXhGvnBn0sae50YYtI
	 JcDHQ7P+PEkGjfMD/Ms6tP5Z0MERDCsC5lKEM0rKi7MxacL3rN+KIBzo6Hgw2BCMPSBbX
	 5/bYH06382vtXIm5Be8ye3sjjF+qG0wZ2GnCzdn+JCt3alw4dbuc1HGwqYdPYPyijZUOn
	 aRtKEiiwNmM1eO+eXep1DYWehDEYd/An7EgxwYaDPlMqt2llpT/fV3A16pW3V/+ohH3a3
	 rrOwFHWBy3VUUJe2SHxopdWXdL2fng3sEvcSCQQdBj56Ri/lQD4D2xLmKOmU/G+ae6g==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528159;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=NkhVMZ+ylrm9js4lYnl5P1N4svHCBgGmhFq+aJ07O9o=;
	b=ZoOB8lynFqcygLNBMacr4r1/ZDWcvcV5sGTDiFeWz5GUWMx6xG9EcB64PGfgkJKqNnp+
	 2BUEbfJse7ucI+A9BXzqrj4LePsr7U5MIDXa17G9riXtSrK27/HdJG7h8vHDOXz+Hs+75
	 ihDeVsEUzwzMdnZxV4ZH0qdUZUfsOCPxIPHGknfS8GeqoOKCk+dslblC0Lfcsn88AkMfz
	 S2B4F2UaYCDDCFwamWXIb+atCstzfi/bWllYkp1NCSCMtvW9VkT3WA9liomDjUAVLwRgW
	 jSQPMUcD8jSyZ4tzD6wRhmnEsxR3Kx/FnVfNZJBdSThgO6nLeKG0MbqfWSdbxh3XH9A==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=eOmB9zwU;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 945F1606A681
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:36 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 945F1606A681
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=eOmB9zwU
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528155;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=NkhVMZ+ylrm9js4lYnl5P1N4svHCBgGmhFq+aJ07O9o=;
	b=eOmB9zwUQUWIGZstokuu1FwV9x4VLd+djqQdgDGWrMFAmUakQr1pbjARQbSFWHyrvJXFR1
	w2NcKJQgd20oMxZl9dYrmxiiyx5diy/FwaBxoqPkJM9vFREj03/uHbOsm8hYRGKfkaKIgX
	veXr+LyMzaNHrPo1BgvALvjK286nLhQ=
Received: from mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-295-7fdNtCYJMKSztCsMKvVZfQ-1; Thu,
 17 Dec 2026 17:22:33 +0000
X-MC-Unique: 7fdNtCYJMKSztCsMKvVZfQ-1
X-Mimecast-MFC-AGG-ID: 7fdNtCYJMKSztCsMKvVZfQ_1797528152
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id C0D8C1956059;
	Thu, 17 Dec 2026 17:22:32 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id B49DD30000E7;
	Thu, 17 Dec 2026 17:22:31 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 25/40] trace-cmd record: Prevent out-of-bound read in disable_func_stack_trace_instance
Date: Thu, 17 Dec 2026 18:21:39 +0100
Message-ID: <20261217172154.749973-26-jmarchan@redhat.com>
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

In disable_func_stack_trace_instance(), memcmp() is used to compare
two strings and use the length of the first string as the size
argument. However, the second string ("function") can be shorter than
the first (e.g. "function_graph") and the call to memcmp leads to
out-of-bound reads.

Use strncmp() instead. Also check that content isn't null.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 tracecmd/trace-record.c | 4 +++-
 1 file changed, 3 insertions(+), 1 deletion(-)

diff --git a/tracecmd/trace-record.c b/tracecmd/trace-record.c
index d1566cdc..79a00b74 100644
--- a/tracecmd/trace-record.c
+++ b/tracecmd/trace-record.c
@@ -2007,8 +2007,10 @@ static void disable_func_stack_trace_instance(struct buffer_instance *instance)
 
 	content = tracefs_instance_file_read(instance->tracefs,
 					     "current_tracer", &size);
+	if (!content)
+		return;
 	cond = strstrip(content);
-	if (memcmp(cond, "function", size - (cond - content)) !=0)
+	if (strncmp(cond, "function", size - (cond - content)) != 0)
 		goto out;
 
 	set_option(instance, "nofunc_stack_trace");
-- 
2.56.1

