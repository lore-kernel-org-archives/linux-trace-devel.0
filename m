Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528138;
	b=ZiQQ1RV3MHRPmVYsxb7MVVFqxzqDkUed01Zk43EMRkDFvuXp5Ux7X5zCscExqs3pYWxe
	 9QXQzWfs2ahL8KWc78aD7fQYyua30zwKf/Rf2AQ4Mpecvx8JLM/XEbn196HRXULns5Pcw
	 /aQc+1juEWx33yVP213BIBP0aaHSixL54rWjFC29XiWJd6g65WaCRK6dK3+PlGgao3W2V
	 Z+EI97tpU7Et4KvmlNfIG+M28MF2EyL5kubwDfgpaV684svcxUrQk6UAL1KOcmC2Xx53Q
	 B9lyAvSrWEdmyEzMNvZ9XXru/geuYcYWTTNXGQQSzphYHHYvcSfyhn1C8avj3OotIfQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528138;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=+Kx8JX8JLc9Ed+aQnH/IJ2ebT+yx08Lzsln1YhaddHk=;
	b=DxRLl42PRHr+1xLsfzMFLXS9Sp4bHuo0Q7HX3LrAv3P2JF9gpeMWsEZz/JVCLYWWd5x0
	 LcA/m/SID341TUK4Ld/+GS+RSER1B4RXgSKNxM2ZnFhDjHyKOHsUKmxcchPZcRxeBHlUV
	 RbX9MenY7IyW5CbJ+piMxvm2NqZ/vWTIaNDFV9o2CgZtCp5QTnn9WWpicNHBBu6ueOkwr
	 3HPjboHr/V6k/m6Cj1e/yYElaiJAPIgTgvK4Rm0HsgpWuqoCUIUd7q09B9dl8DwmMGjTZ
	 75g783W9bcMjpnrqaH+0mHeToF3QlV/3iXEscZLD95yX5BqPFhzCvn+mPLylgM1C0lg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=hiaByMmH;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id B45C8606A681
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:17 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org B45C8606A681
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=hiaByMmH
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528136;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=+Kx8JX8JLc9Ed+aQnH/IJ2ebT+yx08Lzsln1YhaddHk=;
	b=hiaByMmHqt5ZC+lKEZGJrKjjJoajm0DbuCrbFp+yLrHymtPYUyf9SBhcOftlcFRNZawGoe
	hbQKxY80rQvgiPwYG6JyYL+7Ta+oH/PSt8D5h5ToCYwUClKrH2nOY3q79e5B195A+6AyZ3
	ZnyuCWLH4uK1rtDyEETodLm8N8GrOQI=
Received: from mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-686-YQOAx7QFNyKTLgXnPqOzXw-1; Thu,
 17 Dec 2026 17:22:12 +0000
X-MC-Unique: YQOAx7QFNyKTLgXnPqOzXw-1
X-Mimecast-MFC-AGG-ID: YQOAx7QFNyKTLgXnPqOzXw_1797528131
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id A7A3D19560B2;
	Thu, 17 Dec 2026 17:22:11 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id A1F163001076;
	Thu, 17 Dec 2026 17:22:10 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 10/40] libtracecmd: Remove the unused size variable in tracecmd_write_cpu_data()
Date: Thu, 17 Dec 2026 18:21:24 +0100
Message-ID: <20261217172154.749973-11-jmarchan@redhat.com>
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

The size variable in tracecmd_write_cpu_data() is set, but never
used. Remove it. That also prevents a compiler warning.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-output.c | 2 --
 1 file changed, 2 deletions(-)

diff --git a/lib/trace-cmd/trace-output.c b/lib/trace-cmd/trace-output.c
index 8fd66024..12e1fed1 100644
--- a/lib/trace-cmd/trace-output.c
+++ b/lib/trace-cmd/trace-output.c
@@ -2857,7 +2857,6 @@ int tracecmd_write_cpu_data(struct tracecmd_output *handle,
 {
 	struct cpu_data_source *data;
 	struct stat st;
-	int size = 0;
 	int ret;
 	int i;
 
@@ -2882,7 +2881,6 @@ int tracecmd_write_cpu_data(struct tracecmd_output *handle,
 
 		data[i].size = st.st_size;
 		data[i].offset = 0;
-		size += st.st_size;
 	}
 
 	if (i < cpus)
-- 
2.56.1

