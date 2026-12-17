Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528142;
	b=t7EOlukofinXcQ7hEGORyKxNWIPyFc8+RZn2XpFCL9L/Nd8e6FXasd/XHjHxwXTV1O2q
	 FyEbUBZ4erbDrhZDCb038wepNhNQ9T44dHyT5k15ILNSIlnFZgmkqn9L3epiKlIuNKk1W
	 9bMIfygnVDlwrgHd7XcPtfkY61Xk4Xa8NZrCyhXqKn6Yb4MyEaBY1NI9PDBwtm0USHDkt
	 MYk/N+31sq+ZVmH7kpEgHEYTvCpuD32wg9uA9DYcvPtIodtgN2gszeRX81ILGmw8QyG4l
	 nDtNUlWu+2efXgofnLrTLD2YFfQnJ2dbAPcHrdtOMACn0nn2W1DfOBnEh/jX6aA7+Jw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528142;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=jnBrwtGbc/eQsXPEb60uHeUZfba3c1/ltLv3RgJc070=;
	b=b+FK7Z09kvFIJKwz3jjDx6iJASdgAOLUm9uAEeWXYTVsPI/fQWyfOvN13r2rdxOJ+4kN
	 srHZNedA9z+I7Zxe39Q4/Gk0CFalmjKmMLzxm2lxITlmgCo6wxSE/XCw0nB05lY2vxfdN
	 hvQV0db9xjmYE/RP9rpe4T45vHlgX9vKz/Vndq/4Gqc4FxQCam0EXsZwdExKL/qkgswzv
	 tGLaqyn2fHdxiFhBa7sgoTfMpu5uPjZnTsb1JkcYZ8dA2Es1nK94otGY/1mt49Zc1qX+f
	 gE6+xi1soLTq73hEv/rRQiSC8kChhXm09H0CzR1F4qf3Vj7xtIPexK2pj/I40ytc8fg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=ey3Yo3qs;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id A6320606A33A
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:21 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org A6320606A33A
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=ey3Yo3qs
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528140;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=jnBrwtGbc/eQsXPEb60uHeUZfba3c1/ltLv3RgJc070=;
	b=ey3Yo3qsG9QcI0blQgzffv6GclFndfIqo2pHRA0IU56FVO4CZpZrfD52Q4K4Uf7r1Ucwht
	X5yPbOXMH9daZRY02Uf5Bxbdgtlip/3zzF8wnCVMPML3oMGZdAZZd/w28Hqkj2ouQSF9rH
	3hMX6DvNZFtB4g5Dc+DaSrU/NkbcMXo=
Received: from mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-176-veFWqIwjNNWuw_O1diQvqA-1; Thu,
 17 Dec 2026 17:22:16 +0000
X-MC-Unique: veFWqIwjNNWuw_O1diQvqA-1
X-Mimecast-MFC-AGG-ID: veFWqIwjNNWuw_O1diQvqA_1797528136
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id D40FB19560B9;
	Thu, 17 Dec 2026 17:22:15 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id CDB7B30010E9;
	Thu, 17 Dec 2026 17:22:14 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 13/40] libtracecmd: Check that the size of the CPUSTAT and PROCMAPS option is not zero
Date: Thu, 17 Dec 2026 18:21:27 +0100
Message-ID: <20261217172154.749973-14-jmarchan@redhat.com>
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

In handle_options() for the CPUSTAT and PROCMAPS case we set
buf[size-1] without checking that size isn't zero first.

Check that size isn't zero before accessing buf[size-1] to prevent an
out-of-bound access.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-input.c | 8 ++++++++
 1 file changed, 8 insertions(+)

diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index 549bd420..a62f115b 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -4180,6 +4180,10 @@ static int handle_options(struct tracecmd_input *handle)
 			tracecmd_enable_tsync(handle, true);
 			break;
 		case TRACECMD_OPTION_CPUSTAT:
+			if (size == 0) {
+				ret = -EINVAL;
+				goto out;
+			}
 			buf[size-1] = '\n';
 			cpustats = realloc(handle->cpustats,
 					   handle->cpustats_size + size + 1);
@@ -4222,6 +4226,10 @@ static int handle_options(struct tracecmd_input *handle)
 			tep_set_cpus(handle->pevent, handle->cpus);
 			break;
 		case TRACECMD_OPTION_PROCMAPS:
+			if (size == 0) {
+				ret = -EINVAL;
+				goto out;
+			}
 			if (buf[size-1] == '\0')
 				trace_pid_map_load(handle, buf);
 			break;
-- 
2.56.1

