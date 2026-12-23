Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.13
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798051786;
	b=gOtpA3UDZfLk7afEe/rqUCFfq2sUWjSg9BEFuoKmJtuxMUJHgx5U92lW168PtBd/INir
	 k1pFT1EOuofRl7P/14TIvRBaRRh1RqIA92ZbUXt7vguMNKd42HQ+Hz84W4qKJ439JsKZ3
	 Rt5AuStEsMWD1BoGWbNm6RBisEzXGEuHNmIoL7c4VCrikziNSS1lTNNL2BNIYmvnoJe3S
	 0a++3Y3uN4z93YYmTF+Wvl7hmUMacSxKqMt6rFN//Dnvn+LzPHjX2IBDfWvwi8q7sLXmZ
	 BAbc2l7vJioWhVbeHe+SrQZ3fWNz5PFbqRtS8vKzEfD3iNRlhDkeF2GOdQtDfs+o5Mw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798051786;
	h=DMARC-Filter:Received:Received:Date:From:To:Cc:Subject:Message-ID:
	 In-Reply-To:References:X-Mailer:MIME-Version:Content-Type:
	 Content-Transfer-Encoding:X-Stat-Signature:X-Spam-Status:
	 X-Rspamd-Server:X-Rspamd-Queue-Id:X-Session-Marker:X-Session-ID:
	 DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=RttPrvQQ0lZvHfVV+iB2u1pmnWpX3UO2fXosq+kyeFo=;
	b=UN1Y1fkO3VLZqVDWVYNhLrelc4n8qzYpP20S8fRDH2DsjOQGWEqRbYvEPcnZGljAYUuu
	 +5rK/+NpW/YLvNDZj9TC+2UVD2a4A2U5F8jWHSB8dCWEqcI7bScX77to393PSQgdak07z
	 6ku/s2oqv+QwEFYqUdWAvRsOqO9ogajcMkFVIc4XNYhItefIoHNhlD7ccgeYfvidsqZ2g
	 cARWTwglMW3JjNk8sE8WpyHq3SKNpIMZ+BZahGUpgf0Qe4HfeEHCM+xOTx0Hzkhtnz25U
	 q9EaxC2u+VDNGoFwpv56VWdBOqBAIz5hmfrGmzorYZcyBMOIqQlDRZAI+GZZnwMEJWw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=0yq4chap;
	arc=none smtp.remote-ip=216.40.44.13
Received: from relay.hostedemail.com (smtprelay0013.hostedemail.com [216.40.44.13])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id BC47D606A31A
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 18:49:45 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org BC47D606A31A
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=0yq4chap
Received: from omf02.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay05.hostedemail.com (Postfix) with ESMTP id 982C840893;
	Wed, 23 Dec 2026 18:49:44 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf02.hostedemail.com (Postfix) with ESMTPA id 6312580014;
	Wed, 23 Dec 2026 18:49:42 +0000 (UTC)
Date: Wed, 23 Dec 2026 13:49:41 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: Jerome Marchand <jmarchan@redhat.com>
Cc: linux-trace-devel@vger.kernel.org
Subject: Re: [PATCH 08/40] libtracecmd: Limit funcgraph depth to prevent DoS
Message-ID: <20261223134941.5cf175c1@gandalf.local.home>
In-Reply-To: <20261217172154.749973-9-jmarchan@redhat.com>
References: <20261217172154.749973-1-jmarchan@redhat.com>
	<20261217172154.749973-9-jmarchan@redhat.com>
X-Mailer: Claws Mail 3.20.0git84 (GTK+ 2.24.33; x86_64-pc-linux-gnu)
X-Mailing-List: linux-trace-devel@vger.kernel.org
List-Id: <linux-trace-devel.vger.kernel.org>
List-Post: <mailto:linux-trace-devel@vger.kernel.org>
List-Help: <mailto:linux-trace-devel+help@vger.kernel.org>
List-Subscribe: <mailto:linux-trace-devel+subscribe@vger.kernel.org>
List-Unsubscribe: <mailto:linux-trace-devel+unsubscribe@vger.kernel.org>
List-Owner: <mailto:linux-trace-devel+owner@vger.kernel.org>
Precedence: list
MIME-Version: 1.0
Content-Type: text/plain; charset=US-ASCII
Content-Transfer-Encoding: 7bit
X-Stat-Signature: qsxzekcqbomgwrb1a681pmtrqk37krqf
X-Rspamd-Server: rspamout02
X-Rspamd-Queue-Id: 6312580014
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX18qZshtf9A8KUrRURk1LZoM7VDPlWTTLa8=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:cc:subject:message-id:in-reply-to:references:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=RttPrvQQ0lZvHfVV+iB2u1pmnWpX3UO2fXosq+kyeFo=; b=0yq4chapSPjeUCsZ4BVXm/EMSqsduGJwJ9K7Hl5C/YGx3WgPBQAX6xl+UAxiJI8MnIjLfdG+uHMpinTj70IeMId8T06uMCG9a/6PwoLGiAgtZr+7N7DN8YU/u1nMW1i0RPsEC4ksE0y1nWq4sVLVVeKNFkUsYFaZl5U+APtnO1g=
X-HE-Tag: 1798051782-109441
X-HE-Meta: U2FsdGVkX1+NcLbs6OtKUSxWX+pqbw0FZPRdXUiIPbMKFW3xzACHvg3LPibZ6BDiPAXGBeCX/8aMRJPwbq18aVf+er+b1R3BT57mBWmwWku197pq7fGqMTTqRY0IScplPlwUgADZ/fmuMSm51kR+ApHeM4/kbnFcJ4o5HMALpv2/xd4DP8PN1jRmm8m4IGApWADJGQDaoMeiBFSIEePUoj+Vgq4/2hZYdi0CJcXsYgnsLd0ftHH0adhC7v3chNlwl0tP6SjqoqxNniCJUZ7bdP3McvGIsUDASHaEO11jqebdMNTS2ov3rs5cW31GvCsKtQMrMztqMKH4R2lm+idfX8P/68OmcStnXJHHzlOWT9UrhkEd8A4UhfoKVe7rqgKeKkfSpH4pTpckEIaXn5UeNQ==

On Thu, 17 Dec 2026 18:21:22 +0100
Jerome Marchand <jmarchan@redhat.com> wrote:

> Add TRACE_GRAPH_MAX_DEPTH (1024) to limit indentation loop iterations
> in funcgraph formatting. Without this limit, malicious trace files with
> large depth values can cause excessive CPU consumption.
> 
> The depth field from funcgraph_entry and funcgraph_exit events is now
> clipped before being used in indentation loops in:
> - print_graph_entry_leaf()
> - print_graph_nested()
> - fgraph_ret_handler()
> 
> This prevents a DoS attack where crafted depth values could cause a
> huge number of iterations per event.
> 
> Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
> ---
>  lib/trace-cmd/trace-ftrace.c | 13 +++++++++++++
>  1 file changed, 13 insertions(+)
> 
> diff --git a/lib/trace-cmd/trace-ftrace.c b/lib/trace-cmd/trace-ftrace.c
> index 069ed51b..de1dc27d 100644
> --- a/lib/trace-cmd/trace-ftrace.c
> +++ b/lib/trace-cmd/trace-ftrace.c
> @@ -104,6 +104,7 @@ static int function_handler(struct trace_seq *s, struct tep_record *record,
>  }
>  
>  #define TRACE_GRAPH_INDENT		2
> +#define TRACE_GRAPH_MAX_DEPTH		1024
>  
>  static struct tep_record *
>  get_return_for_leaf(struct trace_seq *s, int cpu, int cur_pid,
> @@ -274,6 +275,10 @@ print_graph_entry_leaf(struct trace_seq *s,
>  	if (tep_get_field_val(s, event, "depth", record, &depth, 1))
>  		return trace_seq_putc(s, '!');
>  
> +	/* Limit depth to prevent DoS attack */
> +	if (depth > TRACE_GRAPH_MAX_DEPTH)
> +		depth = TRACE_GRAPH_MAX_DEPTH;
> +
>  	/* Function */
>  	for (i = 0; i < (int)(depth * TRACE_GRAPH_INDENT); i++)
>  		trace_seq_putc(s, ' ');

This should be turned into a helper function. We shouldn't be adding checks
for depth size all over the place.

Not to mention, this actually adds a bug in the case the depth is greater
than 1024 as it will incorrectly report it:

	if (fgraph_depth->set)
		trace_seq_printf(s, " (%lld)", depth);

-- Steve


> @@ -335,6 +340,10 @@ static int print_graph_nested(struct trace_seq *s,
>  	if (tep_get_field_val(s, event, "depth", record, &depth, 1))
>  		return trace_seq_putc(s, '!');
>  
> +	/* Limit depth to prevent DoS attack */
> +	if (depth > TRACE_GRAPH_MAX_DEPTH)
> +		depth = TRACE_GRAPH_MAX_DEPTH;
> +
>  	/* In case this is a retaddr event */
>  	if (!tep_get_field_val(s, event, "retaddr", record, &val, 0)) {
>  		retfunc = tep_find_function(pevent, val);
> @@ -453,6 +462,10 @@ fgraph_ret_handler(struct trace_seq *s, struct tep_record *record,
>  	if (tep_get_field_val(s, event, "depth", record, &depth, 1))
>  		return trace_seq_putc(s, '!');
>  
> +	/* Limit depth to prevent DoS attack */
> +	if (depth > TRACE_GRAPH_MAX_DEPTH)
> +		depth = TRACE_GRAPH_MAX_DEPTH;
> +
>  	/* Function */
>  	for (i = 0; i < (int)(depth * TRACE_GRAPH_INDENT); i++)
>  		trace_seq_putc(s, ' ');

