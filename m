Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.11
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798057356;
	b=nYbVhDQkvgyhPlxe098y4/W+HO1BoQ0C+DJ84RhgT6lsXNzUCU2/udtSSIQCJJ2M03TP
	 tqJEHiwOKbYBvkd2L0DUGEhPU5tiGqbFtslPdFUfBFfJnnf9148QHP0ijiV1hpeHkjYUS
	 HpOnQ5qfXhhOJ5pYxqSaRVCVnrH0b0XrK0EYGzEJ5pBkMEpCyYLTVNDhRNx19hnpTbPWR
	 Ix+xUvubgkGPYH2QKl+ZHnHrtA/rayBlmpZ0XScLVl9FIlaBC7ASORuEVeBsEKJH1q97M
	 oDzXaR+xs1L4UmQAPJduQgn//w7Q0IDntz0MXaz8PA/0hPqK6RDBRgKE2iLXGtUN2ww==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798057356;
	h=DMARC-Filter:Received:Received:Date:From:To:Cc:Subject:Message-ID:
	 In-Reply-To:References:X-Mailer:MIME-Version:Content-Type:
	 Content-Transfer-Encoding:X-Rspamd-Server:X-Rspamd-Queue-Id:
	 X-Stat-Signature:X-Spam-Status:X-Session-Marker:X-Session-ID:
	 DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=sH/mZ5tIZBmJI1G4G2YiiD1Xpz/W29YCC6cen5SL7a8=;
	b=zPgxp3fwNPTSaDzE9tBpUUOk+blBiyCg+O/n3UTF18/1430bFMfW2svxJfW6rxDiMgAv
	 bi6uxK/Vsssj9VSDPrrp7KVzvwl88rnx3PvNQmQUuWPm5X+wgtLkcnvLaDPAw8UsxUNt4
	 nv7GUH2xFPlMUsgx8hUJ8xTwXUH0XfF5zqH6oy88KOFCNxvv5SFPSMQ0S2uIU2byKYCuB
	 dHN+X64R+UMbzbFVGhIG3WEEas+G8Eu0rOUtBTZGRzJGphx9PirqYuO3vouOXta6j43c9
	 03T5tTw69KzkHoPcn2Uffzh9WbCmswVgCghoa8WBvzc6BvceSz3ZOo/zEvhMptmGBxg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b="xxCxe7L/";
	arc=none smtp.remote-ip=216.40.44.11
Received: from relay.hostedemail.com (smtprelay0011.hostedemail.com [216.40.44.11])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 255D1606A31A
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 20:22:34 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 255D1606A31A
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key, unprotected) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=xxCxe7L/
Received: from omf07.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay07.hostedemail.com (Postfix) with ESMTP id 9D077160431;
	Wed, 23 Dec 2026 20:22:33 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf07.hostedemail.com (Postfix) with ESMTPA id DCF6B2002C;
	Wed, 23 Dec 2026 20:22:30 +0000 (UTC)
Date: Wed, 23 Dec 2026 15:22:28 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: Jerome Marchand <jmarchan@redhat.com>
Cc: linux-trace-devel@vger.kernel.org
Subject: Re: [PATCH 15/40] libtracecmd: Add size checks to handle_options
Message-ID: <20261223152228.115340a5@gandalf.local.home>
In-Reply-To: <20261217172154.749973-16-jmarchan@redhat.com>
References: <20261217172154.749973-1-jmarchan@redhat.com>
	<20261217172154.749973-16-jmarchan@redhat.com>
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
X-Rspamd-Server: rspamout05
X-Rspamd-Queue-Id: DCF6B2002C
X-Stat-Signature: hhtq5uuiw81psa3xacqf4nbqa1a45udc
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX19wXmNdhi0i0lc2urBUa00N03ZGBQErjS4=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:cc:subject:message-id:in-reply-to:references:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=sH/mZ5tIZBmJI1G4G2YiiD1Xpz/W29YCC6cen5SL7a8=; b=xxCxe7L/XYMk9oqO0uuWbqph5lpZ51gM13e3h4hd6de9FJDV0TsNztchQzm09GoDq47hEhmS58Df1+SYq9mF2HmT6/Zi0JXHesHvbdgDf+Yfc881X4QDGinXjXZtnECYYnAUZhbOK1ReBFV2XwflrzrYqbS9IfOR/N+zR9sjeWQ=
X-HE-Tag: 1798057350-137362
X-HE-Meta: U2FsdGVkX18lU6m80anU6DBcUu3cuCLLqkxlevX4G3JwlZ5ib98pQckTzsMPgIDYcwA7Pc2C3rryl/MrkHfI2xmAwXtbO77Q+663tdOox5eFg7sZz2VaeKgXqK8r/nPlD3NXE0egAxzmIfzCGkqWxMJ/04A6+au0MXg/In/c9hZMm9XbSBl0yohriZGgYn0SHefUWPYl2PdDLIf7N9sa2JxGdsbn7yHvsQHqC8ZgKRoNZ+ia4hgIbjeO+s5ytDSegx17stLfArUXZGKkPS82KQJNgb4mA1XHIBqpr6QiYmUif/OchEnRVtX/qn1Uyxe8jOaKnJCKKs/w+CHf9Kxz48iu3CgeEouv

On Thu, 17 Dec 2026 18:21:29 +0100
Jerome Marchand <jmarchan@redhat.com> wrote:

> Make sure that the size is at least the expected size of the option
> when it is known and skip the option if it isn't. Allow the option
> size to be bigger than expected for forward compatibility.
> 
> Make sure that string sizes are not zero and that strings are
> null-terminated.
> 
> The TRACECMD_OPTION_TRACECLOCK is special as it usually contains a
> string, but can also be empty.
> 
> This prevents out-of-bound accesses.
> 
> Signed-off-by: Jerome Marchand <jmarchan@redhat.com>

As I didn't apply patch 9 "trace-cmd: libtracecmd: Use size_t for size variables and arguments"

This one fails to compile. So I'm not applying this one either. Please
resubmit this one with patch 9.

Thanks,

-- Steve
