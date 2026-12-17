Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528179;
	b=HYViy4hEzK8LoiCxrNjjhLVAVjMJaKzQpUAoTuVHkW7MIlRnbfwpF0uzSUxIFH6WdIDC
	 FaUfDD/HE9cWFMw7lruTrZxiJFNXKfGO5dPmxJVfMQZL3LU3duyEyWwXwKyKfRwWb5ttt
	 D5jyIi0ZTh/+vr8I42uyuos8hMP7CgodeT8itdqoeutzClVgCtegPDdJTc6NpO/6OOxF3
	 5rQvKSHU9qCLRkD6zod4oy8YQjHK2iuQiN2bDeJ4vbLPr+mrtF+AKxedaxEb2cjJPT4FV
	 EBbnd4gGteUxXpEa2yYcUGQjakZllJGD9gHB3GZXeLKvRnUF3ZfsU4DzBGtPwDwFN8g==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528179;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=tfIVC2I0z4QiOVAV0A9n6zPWqWX62TO21cL5QU6eqzs=;
	b=Exmz/NxqrZ0n1BSSWSDo/9fC1qFQubhKQkB0YduJDbbroRV6S5/zsfcASB/7sm14aRek
	 5NSY1V5khyYu9zMvIQE/9mHRYi+kCHQMPyH+VUNjl9QeAu7FNctKkPVtEf1/4c0JLqGEd
	 BASxOSKE/PKmJzNpr03Exd0pSDLJ8AFxseb2gb9oM7zzncQZT71Exni0hKvLiUEOq6S6J
	 BrrZY8MhtD12uYsxzK1oMWVEHxIvKuc797NwoKf5BBc4anHTAdyZVYxmJHPtQv/FSgkKO
	 wGZ2zSKEJICb3qIXXBBME3puRBwASpPOmd5xDvbBs+zB1oHjCGE/kg+cvTuXPWtNIdg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=Je5mQra6;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 40BA1606A681
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:58 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 40BA1606A681
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=Je5mQra6
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528177;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=tfIVC2I0z4QiOVAV0A9n6zPWqWX62TO21cL5QU6eqzs=;
	b=Je5mQra66XvGUx4DY96VJnFhXylxPebgdV8ZB9U0hTm2r4moDPLXD+720KFN81/6QJZ1i8
	RzrwKeUxa3lW1nWEybAZH+mygyjeKZIyXeJtjq5dK/xZPkEaz4YeEzbW+V/wQGyMjBGp/r
	5Uxo50TK+Qtm255mBQkgz2tX8lBhMQ8=
Received: from mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-648-OW5wavBqP8KyFAXlsHh3NA-1; Thu,
 17 Dec 2026 17:22:52 +0000
X-MC-Unique: OW5wavBqP8KyFAXlsHh3NA-1
X-Mimecast-MFC-AGG-ID: OW5wavBqP8KyFAXlsHh3NA_1797528172
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id D7EDF1800473;
	Thu, 17 Dec 2026 17:22:51 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id D2B2030000E7;
	Thu, 17 Dec 2026 17:22:50 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 39/40] libtracecmd: Don't ignore failures in msg_recv_trace_req_proxy()
Date: Thu, 17 Dec 2026 18:21:53 +0100
Message-ID: <20261217172154.749973-40-jmarchan@redhat.com>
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

Currently, if any error occurred in the parsing loop if
msg_recv_trace_req_proxy(), we just break the loop, free msg and
succeed (return 0).

Set a return value if needed and jump to the error path when an error
occurs in the parsing loop.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-msg.c | 8 +++++---
 1 file changed, 5 insertions(+), 3 deletions(-)

diff --git a/lib/trace-cmd/trace-msg.c b/lib/trace-cmd/trace-msg.c
index a4ef0044..5630644c 100644
--- a/lib/trace-cmd/trace-msg.c
+++ b/lib/trace-cmd/trace-msg.c
@@ -1359,8 +1359,10 @@ static int msg_recv_trace_req_proxy(struct tracecmd_msg_handle *msg_handle,
 		param_length = ntohl(param_length);
 		p += sizeof(int);
 		buf_len -= sizeof(int);
-		if (buf_len < param_length)
-			break;
+		if (buf_len < param_length) {
+			ret = -EINVAL;
+			goto out;
+		}
 		ret = 0;
 		switch (param_id) {
 		case TRACE_REQUEST_ARGS:
@@ -1373,7 +1375,7 @@ static int msg_recv_trace_req_proxy(struct tracecmd_msg_handle *msg_handle,
 			break;
 		}
 		if (ret)
-			break;
+			goto out;
 		buf_len -= param_length;
 		p += param_length;
 	}
-- 
2.56.1

