Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528125;
	b=kDte6HyWMQ1vZeh1fHi+xnYNTWkgFfk2aV8CgMzEQnrKOEoIXUcy2TUU8vNouyylwN8C
	 dAJHvBdFt8dLY0Hs3MXhgvMLcWqNLEzSy7dftE4/5oBZ1F4u9MH3WjRy6uqE/blYGm9CZ
	 2U/qzgn6Ry7jdpigs8U8d/IjXNalDcCdtZKhOE9cF3/IYrUaHuYnaLT2wQW+l8T1CKAVX
	 h5tu+RwTGBpLDWM4V9eD3PC8u/6y+c9eq2ryk4HVOyT6adB9gUzaSEndTyLzk9aS6tMI9
	 gUZ0pjA+eKxhfEyoznZExKCcIdyI8Jlt4ymVFaBIiktKiB2z3YWCqjuo9nyiliC/9Hg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528125;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=KmBWnQ69FGAXD7/Rtzo1MorzxLh7o5BmfRe/+fzdJts=;
	b=2/yhwI9hvnrIamVrRAalDolNBaPLGVGjwgIzHuhWCy+y71wmm2yq499zqz02Xzk8zSEt
	 T+N0aEDtePvhEs3P3TDsWZgFxerhRfnPmycG4pe6YYooeWzIJgI5znmGqb7zaNHdx78sb
	 INffhV3uJHt81X/77ICkNwIbYoit07NoMKSVZdjYt5TToEsTk3pP1H/T1f1KpAaJGYOJh
	 GA2peamanCpUCWCCWN1pKnkCmr3EzioLRequKX6BzTnXBheyZdh5K4HThndM6rq0SOEVn
	 v/X+jVFRPBQN6Yc/BR5Gilnd+ot8JC7/NWuJulDaBXOqfs+zfLAxLr7+5a6vCWkB76g==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=e06EMUX5;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 21E87606A681
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:04 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 21E87606A681
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=e06EMUX5
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528124;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=KmBWnQ69FGAXD7/Rtzo1MorzxLh7o5BmfRe/+fzdJts=;
	b=e06EMUX50zkfv6O0e+AmTFkLQYTgvClEdNodzGejZ/scUryM2ibC2efNWYwFJhCdTOtGjG
	3BDM0on2QZYKDxGAJFqQIHlM5ygEkxIYbTMNxIwpIQYP3eU+sMkKImiY39hymCUEtBon4X
	hHnauICn0CK2ZEkBCb4V8SOj/TYYLR8=
Received: from mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-328-L284anI7PpSyUdqBH0QNaw-1; Thu,
 17 Dec 2026 17:22:00 +0000
X-MC-Unique: L284anI7PpSyUdqBH0QNaw-1
X-Mimecast-MFC-AGG-ID: L284anI7PpSyUdqBH0QNaw_1797528119
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id CB4A21956069;
	Thu, 17 Dec 2026 17:21:58 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id A858C30000E7;
	Thu, 17 Dec 2026 17:21:57 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 01/40] libtracecmd: Check that the kallsyms and printk sections size do not wrap around
Date: Thu, 17 Dec 2026 18:21:15 +0100
Message-ID: <20261217172154.749973-2-jmarchan@redhat.com>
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

In read_proc_kallsyms() reads the size of the kallsyms section and
then call malloc(size+1). A crafted trace.dat could have 0xFFFFFFFF
there so size+1 could overflow on 32 bit architectures. Then the zero
sized buffer would be passed to do_read_check() leading to
out-of-bound writes.

The same issue also exists in read_ftrace_printk().

In both case, check that size + 1 can't overflow.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-input.c | 4 ++++
 1 file changed, 4 insertions(+)

diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index 8e30a8d3..a203425a 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -969,6 +969,8 @@ static int read_proc_kallsyms(struct tracecmd_input *handle)
 		handle->file_state = TRACECMD_FILE_KALLSYMS;
 		return 0; /* OK? */
 	}
+	if (size >= UINT_MAX)
+		return -1;
 
 	buf = malloc(size+1);
 	if (!buf)
@@ -1006,6 +1008,8 @@ static int read_ftrace_printk(struct tracecmd_input *handle)
 		handle->file_state = TRACECMD_FILE_PRINTK;
 		return 0; /* OK? */
 	}
+	if (size >= UINT_MAX)
+		return -1;
 
 	buf = malloc(size + 1);
 	if (!buf)
-- 
2.56.1

