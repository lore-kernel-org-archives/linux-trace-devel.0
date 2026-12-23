Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.11
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798052728;
	b=RdIZ3MFF2VLVFpkSK9AgoUGuafoLj3/ITfB30e0MbhB42w93a1Auc/pdGb+ZUeiS0dKF
	 dswZig0h9maocTumzEopbGGYnOIyVDQF1j3f3uq7eWBhASjVs8ebU3gYc9YxSOJms6rAQ
	 d0Gr1DOvVzKtCvJz5AjZdqNICvGBzd0CyPF6gjZcrA6CULgP9rGqBTp7UGagKXxcdbcW4
	 pRNRH+hPpcRkk+G5R/BNNcG8bHEEbCequKggAN9alWwoY79rZdlbwGaBeuzg46MAI9/lZ
	 iU3u7jP2IkZ502+FG+IZc8RNB/WaRYhSpZS5MfZdKvxjXn+gS/mS4OCPwNjGKm3eESQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798052728;
	h=DMARC-Filter:Received:Received:Date:From:To:Cc:Subject:Message-ID:
	 In-Reply-To:References:X-Mailer:MIME-Version:Content-Type:
	 Content-Transfer-Encoding:X-Rspamd-Queue-Id:X-Rspamd-Server:
	 X-Stat-Signature:X-Spam-Status:X-Session-Marker:X-Session-ID:
	 DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=96AGIGvjGS+tIg2HSEjOYrqY+oj1aLQqF0HJmFjUpoc=;
	b=Zdas29WAW033DjyLdvIWjeuqv8jAEfYTES5apAIgpufxRIcHQUQpYgu2jicnwzNQauVR
	 08R1/XMCE1M+tzpYe0INqrEt98OBfA9G/KXMxXFnJzwrin5QTq0FXLD7lI0x0u83A9IUs
	 wsb0N9IHvVNh4Za2mnxFfKePt7q6rtwa30X7JslYVaZfieZsuqEjYXx5jqn5WsR6ca5iu
	 cUNVGXH1Pmw37cG/CDQCRo1uU6t90IC8D4TPD8PEQZkHzKPuQzju8lhib0A8B6IZxfeEO
	 ARZU2Jm9yRws27WTIyoUAT+BkiqVTSNJKaEtn58+n7LsQaDrn4npM6Z4I0wN/0idUEg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=wZjgeYb7;
	arc=none smtp.remote-ip=216.40.44.11
Received: from relay.hostedemail.com (smtprelay0011.hostedemail.com [216.40.44.11])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 21B92606A31A
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 19:05:26 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 21B92606A31A
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key, unprotected) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=wZjgeYb7
Received: from omf05.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay07.hostedemail.com (Postfix) with ESMTP id 88518160852;
	Wed, 23 Dec 2026 19:05:25 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf05.hostedemail.com (Postfix) with ESMTPA id D4E032000E;
	Wed, 23 Dec 2026 19:05:23 +0000 (UTC)
Date: Wed, 23 Dec 2026 14:05:17 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: Jerome Marchand <jmarchan@redhat.com>
Cc: linux-trace-devel@vger.kernel.org
Subject: Re: [PATCH 09/40] trace-cmd: libtracecmd: Use size_t for size
 variables and arguments
Message-ID: <20261223140517.48ee1e09@gandalf.local.home>
In-Reply-To: <20261217172154.749973-10-jmarchan@redhat.com>
References: <20261217172154.749973-1-jmarchan@redhat.com>
	<20261217172154.749973-10-jmarchan@redhat.com>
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
X-Rspamd-Queue-Id: D4E032000E
X-Rspamd-Server: rspamout08
X-Stat-Signature: ohb36eff7pgwec48ptspinsbrm9oqiui
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX18D9/mR8zzoAjRjuHK1dRmaAjspVnpS4r0=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:cc:subject:message-id:in-reply-to:references:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=96AGIGvjGS+tIg2HSEjOYrqY+oj1aLQqF0HJmFjUpoc=; b=wZjgeYb7B2ZcYsmcLenqIkBQxxnd4mlub8prl/z568BRlYd1MaT2Ef6iXJtZPanDC6m1njldjflObV0M8Z+rkUE/PtT0SxYk4rtdnDLfJPGeuB4R4upG3rTpWsbcySFhiUU9Thi8KsRi/mCa9ECUIHvhPnVJtrwAFV783DzWPqA=
X-HE-Tag: 1798052723-552680
X-HE-Meta: U2FsdGVkX1+F4rVX9FZuazVLKlF8DUsISGJPj8uc56/KE4KaY9kL8JZSYl/gmdj0RBkTOtorKs2jCmnzfbkGOa2DOsttGkAIpVqWx1qJ2622670f48/IGM426lVEs20qLlMATUULiNSOlzGQw6cZLWWvMOLoDg6j7ZLoLp73fatZ7M33apfnsLNNNNGv3k60GSRHd67iCkp/EEZ1t19ytLa+KUibIUDJK0qKetbq4GV4cdcwxuGnWEkzf9k1sZRRRaAlc/pD2j8e2xPZKKz9TAD9htOwaCCH+CXD3iafL88h0nry4w/xmh8GMJC5aQqMetbgHh6Y3NJMLbHJDx8VTqUhW5xYyYTz

On Thu, 17 Dec 2026 18:21:23 +0100
Jerome Marchand <jmarchan@redhat.com> wrote:

> Several functions take a size or a length as a signed int, while the
> values they receive come from a trace.dat file or from the network as
> unsigned 32 bits quantities. A malicious size such as 0xFFFFFFFF ends
> up as a negative int and bypasses the "size < sizeof(...)" style of
> bounds checks, as is the case for instance in dump_options_read().
> 
> Change those size and length parameters and variables from signed int
> to size_t consistently, and add the few missing checks that the signed
> arithmetic used to hide.
> 

So the change log should not have a list of files modified. It's pretty
useless.

> Files modified:
> 

[ cut unneeded list ]

> 
> All format specifiers updated (%d => %zu for size_t).
> 
> Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
> ---
>  .../include/private/trace-cmd-private.h       |  2 +-
>  lib/trace-cmd/trace-compress.c                |  2 +-
>  lib/trace-cmd/trace-input.c                   | 54 +++++++------
>  lib/trace-cmd/trace-msg.c                     | 11 ++-
>  lib/trace-cmd/trace-output.c                  |  2 +-
>  lib/trace-cmd/trace-recorder.c                |  2 +-
>  tracecmd/trace-dump.c                         | 78 ++++++++++---------
>  tracecmd/trace-read.c                         |  4 +-
>  8 files changed, 83 insertions(+), 72 deletions(-)
> 
> diff --git a/lib/trace-cmd/include/private/trace-cmd-private.h b/lib/trace-cmd/include/private/trace-cmd-private.h
> index 33fa2f80..74b90fab 100644
> --- a/lib/trace-cmd/include/private/trace-cmd-private.h
> +++ b/lib/trace-cmd/include/private/trace-cmd-private.h
> @@ -215,7 +215,7 @@ unsigned long tracecmd_get_flags(struct tracecmd_input *handle);
>  enum tracecmd_file_states tracecmd_get_file_state(struct tracecmd_input *handle);
>  int tracecmd_enable_tsync(struct tracecmd_input *handle, bool enable);
>  
> -void tracecmd_parse_trace_clock(struct tracecmd_input *handle, char *file, int size);
> +void tracecmd_parse_trace_clock(struct tracecmd_input *handle, char *file, size_t size);
>  
>  int tracecmd_make_pipe(struct tracecmd_input *handle, int cpu, int fd, int cpus);
>  
> diff --git a/lib/trace-cmd/trace-compress.c b/lib/trace-cmd/trace-compress.c
> index fe4ab84a..5ed82834 100644
> --- a/lib/trace-cmd/trace-compress.c
> +++ b/lib/trace-cmd/trace-compress.c
> @@ -41,7 +41,7 @@ struct tracecmd_compression {
>  	void				*context;
>  };
>  
> -static ssize_t read_fd(int fd, char *dst, int len)
> +static ssize_t read_fd(int fd, char *dst, size_t len)
>  {
>  	size_t size = 0;
>  	ssize_t r;
> diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
> index 2ee44edf..549bd420 100644
> --- a/lib/trace-cmd/trace-input.c
> +++ b/lib/trace-cmd/trace-input.c
> @@ -645,7 +645,7 @@ static int read_header_files(struct tracecmd_input *handle)
>  	return -1;
>  }
>  
> -static int regex_event_buf(const char *file, int size, regex_t *epreg)
> +static int regex_event_buf(const char *file, size_t size, regex_t *epreg)
>  {
>  	char *buf;
>  	char *line;
> @@ -2461,7 +2461,7 @@ tracecmd_get_cursor(struct tracecmd_input *handle, int cpu)
>   */
>  struct tep_record *
>  tracecmd_translate_data(struct tracecmd_input *handle,
> -			void *ptr, int size)
> +			void *ptr, size_t size)
>  {
>  	struct tep_handle *pevent = handle->pevent;
>  	struct tep_record *record;
> @@ -3605,7 +3605,7 @@ static int tsync_offset_cmp(const void *a, const void *b)
>  			safe_read(ts_offsets->ts_samples[ii].type, 8);	\
>  	} while (0)
>  
> -static int tsync_cpu_offsets_load(struct tracecmd_input *handle, char *buf, int size)
> +static int tsync_cpu_offsets_load(struct tracecmd_input *handle, char *buf, size_t size)
>  {
>  	struct tep_handle *tep = handle->pevent;
>  	struct timesync_offsets *ts_offsets;
> @@ -3701,10 +3701,11 @@ static void trace_guests_free(struct tracecmd_input *handle)
>  	}
>  }
>  
> -static int trace_guest_load(struct tracecmd_input *handle, char *buf, int size)
> +static int trace_guest_load(struct tracecmd_input *handle, char *buf, size_t size)
>  {
>  	struct guest_trace_info *guest = NULL;
>  	unsigned int cpu;
> +	size_t len, min_size = sizeof(long long) + sizeof(int) + 1;
>  	int i;
>  
>  	guest = calloc(1, sizeof(struct guest_trace_info));
> @@ -3720,20 +3721,23 @@ static int trace_guest_load(struct tracecmd_input *handle, char *buf, int size)
>  	 *	int (4 bytes) Host PID, running the guest CPU
>  	 */
>  
> -	guest->name = strndup(buf, size);
> +	/*
> +	 * Make sure the size is enough for at least an empty string,
> +	 * the trace-id and number of CPUs
> +	 */
> +	if (size < min_size)
> +		goto error;
> +	guest->name = strndup(buf, size - min_size);

This should be split into two patches. One for trivial int -> size_t
changes, the other that does any code modifications like this.

-- Steve

>  	if (!guest->name)
>  		goto error;
> -	buf += strlen(guest->name) + 1;
> -	size -= strlen(guest->name) + 1;
> +	len = strlen(guest->name) + 1;
> +	buf += len;
> +	size -= len;
>  
> -	if (size < sizeof(long long))
> -		goto error;
>  	guest->trace_id = tep_read_number(handle->pevent, buf, sizeof(long long));
>  	buf += sizeof(long long);
>  	size -= sizeof(long long);
>  
> -	if (size < sizeof(int))
> -		goto error;
>  	guest->vcpu_count = tep_read_number(handle->pevent, buf, sizeof(int));
>  	buf += sizeof(int);
>  	size -= sizeof(int);
> @@ -3913,7 +3917,7 @@ __hidden unsigned long long tcmd_get_last_option_offset(struct tracecmd_input *h
>  	return handle->options_last_offset;
>  }
>  
