Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.13
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798051286;
	b=UbAzjvYXfC29G2GYM6yp3oDQyrAA8ISLDZGOdYJSpvIje07H+dTxMuELINqu9x1y3mfb
	 djHzsVOxt/BY2vEfhQDrEVVZ5L8zLQKWE9NiiGl7rbjmpWm1qL1VVCEK1f7vfC/HWBMVR
	 hX5UuXIHupNmdcNYNO7cUJ1L2NQxOjPdLHVUj10BCIGsfhFcTDCigG6BoESmBjQyDP56s
	 r4GAF/wH9L8SnjZDse742R+iaMGEfvyelJzbylIa8kZbtP/GE9l7jf4CevlrdYK3r3FRN
	 jgNu3dO4QWxxfnUgwPttVnU1wM2dNjXKxpHSI0hEl7qU8RwX+I0ws/oUAz7qdHUM8Nw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798051286;
	h=DMARC-Filter:Received:Received:Date:From:To:Cc:Subject:Message-ID:
	 In-Reply-To:References:X-Mailer:MIME-Version:Content-Type:
	 Content-Transfer-Encoding:X-Rspamd-Server:X-Rspamd-Queue-Id:
	 X-Stat-Signature:X-Spam-Status:X-Session-Marker:X-Session-ID:
	 DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=FxDzPO6Ze/AjpRYDWbGIrI5UumyYxGtuMX5rIo84W6Y=;
	b=TOTIs7CwNQaZwumTCZ2qKPL5S+lAgU8nUdN2/JSEs1/isDnDaPmz4TOvtddc+LquPuiP
	 bDZOyWs2Fy6rxZ9UCe/eRL3iiA4cfLBKNKAjJjEgN10iNqawusk9liDKm1JXjU/HdBn/x
	 XvXkAWcI3pgpd4ZCXchcjY5Ip8jQZAz02tfHFFz/zpdhsS6VR5KwD/p/TNwrJz9cofXDw
	 Mj/yqgnnH36YuHCnuSRpTJ+6wyWNtyldVNrm+sAaAqn1BTsqVgfoZXpA8mYeGoiXLCZkc
	 jQmy79d90Rp2bEjdBnXWCPwEimVyvVDHNXZVl7cRN/FL7WLWXxAwwJz7Dd87e/sRlZA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=s6HgZwjW;
	arc=none smtp.remote-ip=216.40.44.13
Received: from relay.hostedemail.com (smtprelay0013.hostedemail.com [216.40.44.13])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 14B2C606A685
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 18:41:25 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 14B2C606A685
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=s6HgZwjW
Received: from omf16.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay05.hostedemail.com (Postfix) with ESMTP id 2C9EA4086A;
	Wed, 23 Dec 2026 18:41:23 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf16.hostedemail.com (Postfix) with ESMTPA id 4260820013;
	Wed, 23 Dec 2026 18:41:21 +0000 (UTC)
Date: Wed, 23 Dec 2026 13:41:20 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: Jerome Marchand <jmarchan@redhat.com>
Cc: linux-trace-devel@vger.kernel.org
Subject: Re: [PATCH 03/40] libtracecmd: fix off by one mistake in
 read_string()
Message-ID: <20261223134120.6bdea539@gandalf.local.home>
In-Reply-To: <20261223133953.169d5c61@gandalf.local.home>
References: <20261217172154.749973-1-jmarchan@redhat.com>
	<20261217172154.749973-4-jmarchan@redhat.com>
	<20261223133953.169d5c61@gandalf.local.home>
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
X-Rspamd-Server: rspamout01
X-Rspamd-Queue-Id: 4260820013
X-Stat-Signature: d9w5gjjf1ei34nrrsqgzjgr3zrkpwh94
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX18EBOiK0g+8pelNQrrFUaOZ20PMkk0iH18=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:cc:subject:message-id:in-reply-to:references:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=FxDzPO6Ze/AjpRYDWbGIrI5UumyYxGtuMX5rIo84W6Y=; b=s6HgZwjWZAzShjxXtmyqe355DRE1jZMw0I/1SbgGwD4FQiZWsO6R7gmmqWVazHtURMTIKfTA2w5Z1rnTCtQiMCZ6/28hCHCxtvfZMzZ4rnP8Yo5Dp3/J9UgL8AGwc6ZoKdBD0rypA+DwzHL3fB652G04Ig2v4DPRVYO9gvPDqqM=
X-HE-Tag: 1798051281-953842
X-HE-Meta: U2FsdGVkX18YKiW4/2bQ2W5a+kR0R6HmrW4EY2Ivhep1Auh6Bk8pX1U8/5t7qTcBshjwqmbScM5XmZpgn14G5D0H8TovqYsj9LmRdQucXxr+xRF3/oHX6bsOPRwr2Ka6iF9WZ3YQyOAt1Rxv8oXohI/kPdkd2/B8rvh8DnhPTmRegiNhWM13jTetnIwt95WlbSZqv+USbkZja+c2jhacfmteG5iBGCrQltW8yxtU34tJ3NbrHvXn9hGUk4xBKf25V7Kgjdbh3AOX+jHHQ2ZCsbIsnWEbuJBw3JY1KvEan+Ful9u9V/jR4+NcA+6sjAbK4HvrEif2c36XIij/vNnz0iqKwhg3vWuQJ/a8pMYyKel1YUUV6HR1S3cVXCgaHbLh

On Wed, 23 Dec 2026 13:39:53 -0500
Steven Rostedt <rostedt@goodmis.org> wrote:

> Since the code above this has:
> 
> 	memcpy(str + (size - BUFSIZ), buf, BUFSIZ);
> 
> This would make more sense (and easier to understand) if this was:
> 
> 		memcpy(str + (size - (i + 1)), buf, i + 1);
> 
> as it matches the earlier memcpy() and the reviewer of this code would only
> have to make the mental mathematics gymnastics once.

BTW, I'm applying everything I don't have an issue with, so you don't need
to send a full series again.

-- Steve
