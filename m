Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.17
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798050174;
	b=uEJeibaeX1hzccyyeaBhmUvm+e6HcS+ma5V7jWWNarrwRgJn54X/cVJ1DjNnmchNeGMd
	 P/cKQ4ZKAaDApvAn1TffOkybci/krv5sPATwqbmn24UwKWFws5ZVSyqgSnYmM/OIK89qC
	 cZIvKVPQPCXtuIYd5mdwiGXK/QZaRmBZ/XTy8T3mFzHiLLMvCttTGmxqen4wIHz4FxtuQ
	 dAdUMIxUd1jiZlZGZsxjBve7yIQXX9+nYiGXKYnakdVoFaxIUW54ZaRjdvmalyhhrzFiW
	 b883UMGKLjULJM+8un5Y8ZEBb/t6HyewBS/UqffUngibtAPTYVu5BAh1DRZyhK2Lltg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798050174;
	h=DMARC-Filter:Received:Received:Date:From:To:Cc:Subject:Message-ID:
	 In-Reply-To:References:X-Mailer:MIME-Version:Content-Type:
	 Content-Transfer-Encoding:X-Stat-Signature:X-Spam-Status:
	 X-Rspamd-Server:X-Rspamd-Queue-Id:X-Session-Marker:X-Session-ID:
	 DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=hTRwg/CCBja+5zQo0zN4NYL3nJPWLwW4cc39Wns1HMA=;
	b=2lL1Masa625+tFOPeXIabHG5wJZ7F2hyXQVFtEow/LyfAHmH+bXya4Z4Iuski/n0fl+G
	 fcpc8UMmughT8OQxkKPY8kv3RObqiRTluBMF8DX2RqZuxYXrj1cXsHO/RjMrYh5B8hS60
	 qHURbDkcumk76WzgtDKdbZWSypDNdA+P1Lt93DN1HeGIwNJEWR7p57K6tqFYwIeHTovV2
	 I1X0H8LCxQi5/onwYR9jU4KSUIHpKxtITVau6V1w8d3Ed8xvuy2glc23zyfh10Mr+Jz6m
	 67mo8WSJndhJMoP3fqXUxzVZu4R0f4xEAlBpjA7WT9dM/cPA6X1bzIIe2NOTby8iwxw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=gAEvfPg6;
	arc=none smtp.remote-ip=216.40.44.17
Received: from relay.hostedemail.com (smtprelay0017.hostedemail.com [216.40.44.17])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id C96D3606A31A
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 18:22:53 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org C96D3606A31A
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=gAEvfPg6
Received: from omf13.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay06.hostedemail.com (Postfix) with ESMTP id EB752A8D40;
	Wed, 23 Dec 2026 18:22:45 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf13.hostedemail.com (Postfix) with ESMTPA id 3B3F520011;
	Wed, 23 Dec 2026 18:22:43 +0000 (UTC)
Date: Wed, 23 Dec 2026 13:22:41 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: frank.heimes@canonical.com
Cc: linux-trace-devel@vger.kernel.org, Benjamin Drung
 <benjamin.drung@canonical.com>, Jamie Dolan <jldolan@us.ibm.com>
Subject: Re: [PATCH] libtracefs utest: Do not require four CPUs in the
 instance reset test
Message-ID: <20261223132241.0237a7cd@gandalf.local.home>
In-Reply-To: <20261215153747.478104-1-frank.heimes@canonical.com>
References: <20261215153747.478104-1-frank.heimes@canonical.com>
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
X-Stat-Signature: rmakb7ez1mmfbczpfdgj1cqw35efh9ij
X-Rspamd-Server: rspamout02
X-Rspamd-Queue-Id: 3B3F520011
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX19aiexNZ4876bMVKfzfoFKsU7O7AjATaOg=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:cc:subject:message-id:in-reply-to:references:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=hTRwg/CCBja+5zQo0zN4NYL3nJPWLwW4cc39Wns1HMA=; b=gAEvfPg68iCHRBLk0X6H44TDw/A+LX/xYcD72U06XcC7Y8GwSQnW99nxrpXvTWFAoyyjkfvxTKdfx7AYnQSHyclOQsdr3N6bk/sQdAhIj45+ZAXLq4ocwZ/dQi3/1gBkaiyJU1hALiCLfjnkIyuzSB/a0n4jUoGVC/jeo8NKLw0=
X-HE-Tag: 1798050163-227050
X-HE-Meta: U2FsdGVkX1+DipZWWxcdESA1s214v9Xe1mGlLnGwmxsWSHs8XzNCaR7/vfrBRHiXYs1NlFvbUJDz5A/ag8qYtMvc8KLYuaFM7QzJ5qRA5TmyrxRMPUFfKsOUNSipsF/9uko5At/X/C4LJISJ+aZbAewa0eECMI7zvzs86wOc4K9eaBmwywLR7WW20KLKOrL5PmxsoeRRidYNOVpTuWa+khNRDsWTq9p4l5rCqc+KcF89cp/QXIoVlNrhSnzb/Z8sdnzXJpBIPfiEySo+clhyGTeEVyzRLNzvP5DqsOFSQI/igUbLVYuztw6t6EpxSGn1+8dhba35kAZ7FBpichwo10SEZrsRFdMpTJoocznHf09l/qqJoORIb7sFgbs06UFSgOgCFKUuEzWzW7t62oy+cQ==

On Tue, 15 Dec 2026 15:37:47 +0000
frank.heimes@canonical.com wrote:

> From: Frank Heimes <frank.heimes@canonical.com>
> 
> The "instance reset" test writes the CPU mask "0f" to tracing_cpumask.
> The kernel rejects a mask with bits set for CPUs that are not possible
> (EOVERFLOW), so the test fails on a system with fewer than four possible
> CPUs, for example in a VM started with "qemu -smp 2".
> 
> The test only needs a mask that differs from the default one to check
> that tracefs_instance_reset() restores the default. Use CPU 0 only, which
> is valid on every system. As a side effect, the mask is now also checked
> on a system with exactly four CPUs, where "0f" is the default mask.
> 
> Signed-off-by: Frank Heimes <frank.heimes@canonical.com>
> ---
> Found while testing libtracefs in qemu VMs for the Ubuntu packages (a VM
> started with "autopkgtest -- qemu --cpus 2" has two possible CPUs). Details,
> including test results: https://bugs.launchpad.net/bugs/2192721
> 
>  utest/tracefs-utest.c | 3 ++-
>  1 file changed, 2 insertions(+), 1 deletion(-)
> 
> diff --git a/utest/tracefs-utest.c b/utest/tracefs-utest.c
> index e48232c..615a94f 100644
> --- a/utest/tracefs-utest.c
> +++ b/utest/tracefs-utest.c
> @@ -3123,7 +3123,8 @@ static void test_instance_reset(void)
>  						      "schedule:stacktrace") > 0);
>  	CU_TEST(tracefs_instance_file_write(instance, "set_ftrace_notrace",
>  						      "schedule:stacktrace") > 0);
> -	CU_TEST(tracefs_instance_file_write(instance, "tracing_cpumask", "0f") > 0);
> +	/* "0f" is rejected if there are fewer than four possible CPUs */
> +	CU_TEST(tracefs_instance_file_write(instance, "tracing_cpumask", "1") > 0);

I still would like to test 4 cpus if possible. Can we make this a conditional?

	if (sysconf(_SC_NPROCESSORS_CONF) < 4)
		CU_TEST(tracefs_instance_file_write(instance, "tracing_cpumask", "1") > 0);
	else
		CU_TEST(tracefs_instance_file_write(instance, "tracing_cpumask", "0f") > 0);

-- Steve


>  	CU_TEST(tracefs_event_file_write(instance, "syscalls", "sys_exit_read", "trigger",
>  						      "enable_event:kmem:kmalloc:1") > 0);
>  	CU_TEST(tracefs_event_file_write(instance, "sched", "sched_switch", "filter",

