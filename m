Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528170;
	b=WO382szKaGVKDVt0bnalusDuvBNAs1I1zSzZon8qA+01BOaJhYt5tITYBGBftZQUcGsX
	 nhX9IzX/2lB21JCFAZQzNWofWzUqqLTkj0ZUf2PKj0yx9UaYHGT1ZV+KK3cmyJ1OCvui7
	 CtmVstGGiIUVln7raLQK2LrG4gdvsMLO4vnSc5Wly3uyPEKm1Mb87CykQFppWvA/z3clN
	 VdI3sFrDX9mYlSXWe72r+3ZZHxnE62S91jRXrtM30iZoHaxSQD703UNcZfckBI6Ydz2da
	 AbKNZ3fdeGAy6Im6ZQkqJWROD9r/AzrLA7mkKmH7BmeS/X1JHSJvMa4vjnzq/IdAitg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528170;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=kR0DROj9aM1aB+/yiYkFURXkmK0uGrw4yvlExQV+7m0=;
	b=0xA8bhnM9zJgORM0jcLsgKcsuCTdoOt7ERXWDIKI4Jyu+KpXibsRQsLJoJKKP0VKx86q
	 YWdHj30TkSH0SWcC3YhoH9/LM62M9pPKV/lEOsIDw8Wa22crf6+8NDdnfiByhHPo04/Cy
	 9bzhXyhJuDeN+Qw9al+A3/g/wkiRsNHYU7Yr8rovV44xuZowsTD6QBZPYjTWS9U9IAxUG
	 Lb8MkVvHYWyS+amU+01XqQe22V3Lu2VBQT4ak9zBu+Q3Ev2ywp83uNMQb0bQMDaX0auAn
	 1gis+fNAYrfTZh2EIOt5ZUTJxGPGift6AhoJfcK9mlnURD493f/pDqmaPo0kA/M2Vew==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=QTWvnYxO;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 52DDF606A337
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:48 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 52DDF606A337
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=QTWvnYxO
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528167;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=kR0DROj9aM1aB+/yiYkFURXkmK0uGrw4yvlExQV+7m0=;
	b=QTWvnYxOsbVLZEZbF87Eev/AVI23q1ZmS4FSOxdgutvd8NafK4SzKmCkSJesioCbJF/SyM
	2gNV2AUxnJLc/LTqI2VC1eEOXayfHglxxULapYjuTKz8J3xR1g7fY2c14zhz+HAs+r6Mby
	X8RijbboyMT4W1pm6fMQcvz9lgu4cy0=
Received: from mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-641-omNjPZIaN_W70MbrOXoMaA-1; Thu,
 17 Dec 2026 17:22:43 +0000
X-MC-Unique: omNjPZIaN_W70MbrOXoMaA-1
X-Mimecast-MFC-AGG-ID: omNjPZIaN_W70MbrOXoMaA_1797528162
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 530E919560A2;
	Thu, 17 Dec 2026 17:22:42 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 4DBF630000E7;
	Thu, 17 Dec 2026 17:22:41 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 32/40] trace-cmd agent: Prevent null pointer dereference in agent_handle()
Date: Thu, 17 Dec 2026 18:21:46 +0100
Message-ID: <20261217172154.749973-33-jmarchan@redhat.com>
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

In agent_handle() argv is initialised to NULL and only assigned by
tracecmd_msg_recv_trace_req()/_proxy() when a TRACE_REQUEST_ARGS param
is present. However, the cleanup path unconditionally does
free(argv[0]).

Check that argc > 0 before freeing argv[0].

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 tracecmd/trace-agent.c | 3 ++-
 1 file changed, 2 insertions(+), 1 deletion(-)

diff --git a/tracecmd/trace-agent.c b/tracecmd/trace-agent.c
index 10a10464..3c2a9e64 100644
--- a/tracecmd/trace-agent.c
+++ b/tracecmd/trace-agent.c
@@ -267,7 +267,8 @@ static void agent_handle(int sd, int nr_cpus, int page_size,
 		free(tsync_protos->names);
 		free(tsync_protos);
 	}
-	free(argv[0]);
+	if (argc > 0)
+		free(argv[0]);
 	free(argv);
 	free(ports);
 	free(fds);
-- 
2.56.1

