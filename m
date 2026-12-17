Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528178;
	b=dDYu1vBVKHYwMWogrQ+XGk6nxLsWHlPOE8Op9z46jLv6drWlpbTuu1iV3waNk9XAGjaq
	 GIsRqgBQ65+9oEfoK1YBOGoeIISp7VQK1fJGESm8f6AFCRtiQctOyPvSTxH1tw8R587rC
	 Ffm1+PtG6DW9gUXjYvSAtKXFROkM1twSVQAtReiC3t9KhnSQsypy7jZFRIbw/NSfxay7u
	 nBL9s13ZgyURRyT05NK/N1/jUwu61gS/oHVhvyWEqmo68PHPtQeJRhbaUxL9IABJyWzpA
	 kWeXBpxaep+u/A0wNUVhvfz6pdRI1bZwSxflP0hcYzpDeRLdcZ1gfJmWy8CZ43iNirw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528178;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=NGl9P0dp6+w7bxMdGr38kYy2aRzxlTVoRLfaH1OAybA=;
	b=SBvrzlHjolMUUE9Cps+jEPxaIt77pwUXw1a5xNemmI8fF+F54EEKqRswkoe+sOzKDGjy
	 7mmMJlg3L4FhAzbjoLBXzj5NcqM8xR1vsqtk41IYkoOwjh5eS/Stc4Hi04f950dJCmCVr
	 OuKora1HucM4XpMkkBSvimj7zXRYlCus3sSny49qZlqB26tAKA6Ce8CHCaq6KSAbFH7nu
	 ODanO0RYGqhapdZVARDb8wKnDUpbk+tYA67JEHbtVtJC/rie3GC9fChuhVoVCrkrULW56
	 d19Dy56qDqX+IstMuzd5kRgKNZAU0Ir1h70pp6JXJRGIHG2wN9q9bbnN2GwhnJAWyfw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=CcRvP1Bm;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 0F48E606A336
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:56 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 0F48E606A336
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=CcRvP1Bm
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528176;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=NGl9P0dp6+w7bxMdGr38kYy2aRzxlTVoRLfaH1OAybA=;
	b=CcRvP1Bm21ErZgEFMmrhgtd9Embe3opMgpY+SISHsfUPCV8vYv1oFjyr4/ZkiS8CiUrj1e
	wvSlPR09BWzMLN0iByveK+iBYiwB6A/9+qsrtBis70fxmoedjC3xonBnY8pN1tC6Fs/Dgo
	oh7srxrC+7rbpGeqM3cP6evo9wkmF8Q=
Received: from mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-150-3guWfTToP66E1zMHNB6MTw-1; Thu,
 17 Dec 2026 17:22:54 +0000
X-MC-Unique: 3guWfTToP66E1zMHNB6MTw-1
X-Mimecast-MFC-AGG-ID: 3guWfTToP66E1zMHNB6MTw_1797528173
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 37C1F18002C0;
	Thu, 17 Dec 2026 17:22:53 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 3C8DF30000E7;
	Thu, 17 Dec 2026 17:22:52 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 40/40] trace-cmd record: Fix use-after-free of instance->msg_handle
Date: Thu, 17 Dec 2026 18:21:54 +0100
Message-ID: <20261217172154.749973-41-jmarchan@redhat.com>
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

tell_guests_to_stop() closes the message handle of every non-proxy guest
instance with tracecmd_msg_handle_close(), which frees it, but leaves
instance->msg_handle pointing at the freed memory. Ten lines after that
call, record_trace() evaluates:

	#define is_proxy_server(instance)				\
		((instance)->msg_handle &&				\
		 (instance)->msg_handle->flags & TRACECMD_MSG_FL_PROXY)

which dereferences the dangling pointer. finalize_record_trace() does the
same for every instance a little later. record_data() has the same bug on
the proxy path: it closes the handle without clearing it, and
finalize_record_trace() then reads it.

Running trace-cmd built with the address sanitizer makes it trip:

  trace-cmd record -A @3:823 -e all -- sleep 1

  ==62242==ERROR: AddressSanitizer: heap-use-after-free on address [...]
  READ of size 8 at [...] 8 bytes inside of 32-byte region
    #0 record_trace tracecmd/trace-record.c:7417

Clear instance->msg_handle at both close sites. That alone is not enough,
because the field does double duty: besides owning the handle, a non-NULL
value is also the "this instance's data comes in over the network, there
is nothing local to write" sentinel in record_data(). Clearing it makes
record_data() treat a guest as a local instance, and since a guest has no
local tracefs instance it then passes NULL to strdup() by way of
tracefs_instance_get_name():

  AddressSanitizer: SEGV on unknown address 0x000000000000
    #0 strdup
    #1 tracecmd_add_buffer_info lib/trace-cmd/trace-output.c:2251
    #2 record_data tracecmd/trace-record.c:4785

So test is_guest() as well at the three places that use the handle as a
sentinel, the way has_local_instances() already does.

Fixes: 4ec34dd1cd50 ("trace-cmd agent proxy: Allow agent to send more meta data after trace")
Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 tracecmd/trace-record.c | 8 +++++---
 1 file changed, 5 insertions(+), 3 deletions(-)

diff --git a/tracecmd/trace-record.c b/tracecmd/trace-record.c
index b64e6b6a..3dc9ddaa 100644
--- a/tracecmd/trace-record.c
+++ b/tracecmd/trace-record.c
@@ -786,6 +786,7 @@ static void tell_guests_to_stop(struct common_record_context *ctx)
 			if (!is_proxy(instance)) {
 				tracecmd_msg_wait_close_resp(instance->msg_handle);
 				tracecmd_msg_handle_close(instance->msg_handle);
+				instance->msg_handle = NULL;
 			}
 		}
 	}
@@ -4717,7 +4718,7 @@ static void record_data(struct common_record_context *ctx)
 
 		/* Allocate enough temp files to handle each instance */
 		for_all_instances(instance) {
-			if (instance->msg_handle)
+			if (is_guest(instance) || instance->msg_handle)
 				continue;
 			if (instance->cpu_count > max_cpu_count)
 				max_cpu_count = instance->cpu_count;
@@ -4760,6 +4761,7 @@ static void record_data(struct common_record_context *ctx)
 				tracecmd_msg_read_options(instance->msg_handle, handle);
 				tracecmd_msg_wait_close_resp(instance->msg_handle);
 				tracecmd_msg_handle_close(instance->msg_handle);
+				instance->msg_handle = NULL;
 			}
 		}
 
@@ -4778,7 +4780,7 @@ static void record_data(struct common_record_context *ctx)
 				int cpus = instance->cpu_count != local_cpu_count ?
 					instance->cpu_count : 0;
 
-				if (instance->msg_handle)
+				if (is_guest(instance) || instance->msg_handle)
 					continue;
 				tracecmd_add_buffer_info(handle,
 							tracefs_instance_get_name(instance->tracefs),
@@ -4839,7 +4841,7 @@ static void record_data(struct common_record_context *ctx)
 		if (buffers) {
 			i = 0;
 			for_each_instance(instance) {
-				if (instance->msg_handle)
+				if (is_guest(instance) || instance->msg_handle)
 					continue;
 				print_stat(instance);
 				append_buffer(handle, instance, temp_files);
-- 
2.56.1

