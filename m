Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528158;
	b=1Eqby/0uT1YtBHwjQrtwJm79bFY5srJVxuJBZ3Igsp47UI29rfUGHWLwxq71AsmcV+lt
	 E6UyB8Gao5Ygu5tPuMzhAKLqdxkhE/EVWiDBiQFmdtXe6b+vxHbrx0Le9t9HXhHzyYAog
	 WWk4dgQyB9+l5PE3cBZwND/YPiGz5AQ5j8jSFh9YJEBWyt1zCp9s5qzIKvoFaA/uXFOnS
	 MNOCetwP4qAA3/i/QpF0BfIU8onLZq6/T+Ibp+MMIo6zY+UmTV187Eixc7b+46+FqEwfI
	 kLfwrGZf8NIwfHFP+7/cDDaZgsMTG65auahsAeRohXQxNoa/vtCAH/EoNcM3QJDZ6vA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528158;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=dnzoJT1gYjhIFjwdzE3wjCNmMdPYAjSlPg+Sgfm2d0M=;
	b=QlKXECRD7Y4H8bsXLXinU3+lBp145wK7cdRSiu1xOKnPmAX4FMbsGJo34G3imB75M43j
	 uvlj+yLE/7zY4C3lbavCzVU7YYUcYcJyI0zoR6DfSSHKu9TgSmhgDh6tyQzpNo0ERnP7K
	 rTZ3YlPMfi7phPPKbNSKGxZtYsGsdU5UJNEC56EqYbvqaHv8+1fHDtvsw9qwAD/qN+GJO
	 PM7MRGqs2D50oswPqSH1RGp1wWzBBx8lihdLYqbRTkU3xvhYcIicg8uiTiEBZ0doyFCS0
	 2QcJ4ij4bxuouD8xhFiGKaAZw0owGvVjDsIc9fdzv/fg11V8l2VjN5opCl32ANSnvlg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=N1p8R4L7;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 94F8E606A687
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:37 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 94F8E606A687
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=N1p8R4L7
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528156;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=dnzoJT1gYjhIFjwdzE3wjCNmMdPYAjSlPg+Sgfm2d0M=;
	b=N1p8R4L7Mzhjw+T5Apo2wPxq4r7fcUG+lxfC4qga1v2nQ+MyKrwkDhVfn4KD8PDM6soZzw
	pitEbLVL7ShgpKqeqOaVfO4lZaWV0mbYSJu2l7sEQrhqqfn66fNiP9HTNg49wIORUKDoHy
	eyfyKPNtnHZknuI06bb0+h5yzftHHq0=
Received: from mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-10-Qu8DE47mP0S8BbE293PmzA-1; Thu,
 17 Dec 2026 17:22:32 +0000
X-MC-Unique: Qu8DE47mP0S8BbE293PmzA-1
X-Mimecast-MFC-AGG-ID: Qu8DE47mP0S8BbE293PmzA_1797528151
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 5BDEB196562E;
	Thu, 17 Dec 2026 17:22:31 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 5FE783001448;
	Thu, 17 Dec 2026 17:22:30 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 24/40] trace-cmd profile: Prevent out-of-bound access in match_task
Date: Thu, 17 Dec 2026 18:21:38 +0100
Message-ID: <20261217172154.749973-25-jmarchan@redhat.com>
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

In find_task(), the address of the int argument pid is passed
tcmd_hash_find() by being converted to a unsigned long* pointer. When
that pointer is read in match_task(), it is also treated as pointer to
an unsigned long, when the original data (int) is shorter on most arches,
leading to out-of-bound read.

There doesn't seem to be any reason to pass the address the of the pid
argument in the first place. We're only interrested in its value. Pass
the pid value with proper casting.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 tracecmd/trace-profile.c | 6 +++---
 1 file changed, 3 insertions(+), 3 deletions(-)

diff --git a/tracecmd/trace-profile.c b/tracecmd/trace-profile.c
index 5142d155..f6be5d20 100644
--- a/tracecmd/trace-profile.c
+++ b/tracecmd/trace-profile.c
@@ -465,9 +465,9 @@ find_and_update_start(struct task_data *task, struct event_data *event_data,
 static int match_task(struct trace_hash_item *item, void *data)
 {
 	struct task_data *task = task_from_item(item);
-	int pid = *(unsigned long *)data;
+	intptr_t pid = (intptr_t)data;
 
-	return task->pid == pid;
+	return (intptr_t)task->pid == pid;
 }
 
 static void init_task(struct handle_data *h, struct task_data *task)
@@ -506,7 +506,7 @@ find_task(struct handle_data *h, int pid)
 	unsigned long long key = trace_hash(pid);
 	struct trace_hash_item *item;
 	static struct task_data *last_task;
-	void *data = (unsigned long *)&pid;
+	void *data = (void *)(intptr_t)pid;
 
 	if (last_task && last_task->pid == pid)
 		return last_task;
-- 
2.56.1

