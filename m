Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=mxTFubNCejo9+byuTElQ/h/CnhjApe/TCuEKD/5BP1jEO0WFcfPsylOQ8K6qrfY/fPVs
	 z94PoColzLomF+hpQc70PAqGHlkxtGcTLkDzzUCo1FNrPMdwWbNW+hSrlrtjMtM0Wvl/+
	 7FrQuGYwON4aPdfBLZW76MvYudX02XNbdUiwCoK8vn50MvpljKPEbCwoClK/79HszR2hj
	 29NOUI0afOE6CQ49anij0cbRCBsmBl5xrvVxtQ1GNrnQTPtT/ENg6CLtOFvtrvfVASiOZ
	 BPy7HGsTFn4hJYXdVr0aITdtZW0JF/LhzvwD4MgiU4pbyCxAUMhFzpSzw3Ex5WmoV8w==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=zxI/Yq7g9L28ILqEwg+e3iWDXaZlqJa8at80xSdIqac=;
	b=gbz5OW3uarF1ML8iQXyJmMSowvaf7qVZy8OSgxYvMfRCCnzAf7uxDKytLoNq+YDnGZLn
	 QcGKjX4MTmPywL+huiv3h8hsQiRkyq6UU3X57j0fVFWQky9cengLPq7p8lFM8HaM/uABP
	 jfVQRiVpoeQKbPUUbjHif1+d8QHC6W8T+faeKKBGNqZBsAPMHEbjp+shl9iPIINeliT+A
	 FXwZwCDUY6RW7ZeuP8b8kxE4Tk8oWbzyG/Y8+nMG3CrWIU/LFdWq442WpLhlZN3ltuSb/
	 05MOllJnE755UoclhgOsmnsLxcikqK9MaxMzlV+16ocd4eNEddsn/9suaqMvdasgFvg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 255F4606A6B0
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 15F221F00AF5;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009huP-1H0F;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 59/85] libtraceevent: Call tep_get_ref() by its name in its man page
Date: Thu, 24 Dec 2026 16:30:51 -0500
Message-ID: <20261224213805.2312680-60-rostedt@goodmis.org>
X-Mailer: git-send-email 2.53.0
In-Reply-To: <20261224213805.2312680-1-rostedt@goodmis.org>
References: <20261224213805.2312680-1-rostedt@goodmis.org>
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

From: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>

The DESCRIPTION and RETURN VALUE of libtraceevent-handle describe a
tep_ref_get(), which does not exist. The function is tep_get_ref(), as
the NAME, SYNOPSIS and EXAMPLE of the same page have it.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-handle.txt | 4 ++--
 1 file changed, 2 insertions(+), 2 deletions(-)

diff --git a/Documentation/libtraceevent-handle.txt b/Documentation/libtraceevent-handle.txt
index fd55712db705..bb3fd9beef31 100644
--- a/Documentation/libtraceevent-handle.txt
+++ b/Documentation/libtraceevent-handle.txt
@@ -39,7 +39,7 @@ The *tep_unref()* function removes a reference from the _tep_ handler. When
 the last reference is removed, the _tep_ is destroyed, and all resources that
 it had used are cleaned up.
 
-The *tep_ref_get()* functions gets the current references of the _tep_ handler.
+The *tep_get_ref()* function gets the current references of the _tep_ handler.
 
 The *tep_kbuffer()* function allocates a kbuffer descriptor that can be used to
 parse raw data that is represented by the _tep_ handle descriptor. It must be freed
@@ -50,7 +50,7 @@ RETURN VALUE
 *tep_alloc()* returns a pointer to a newly created tep_handle structure.
 NULL is returned in case there is not enough free memory to allocate it.
 
-*tep_ref_get()* returns the current references of _tep_.
+*tep_get_ref()* returns the current references of _tep_.
 If _tep_ is NULL, 0 is returned.
 
 *tep_kbuffer()* returns a kbuffer descriptor that can parse the raw data that
-- 
2.53.0

