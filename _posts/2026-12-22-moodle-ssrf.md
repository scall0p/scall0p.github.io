---
layout: post
title: "Moodle 5.3.2: authenticated SSRF via file parameter"
date: 2026-12-22
tags: [moodle, ssrf, cve, cloud-metadata, pentest, unidade37]
---

<style>
:root {
  --content-padding-x: clamp(0.6rem, 4vw, 1rem);
}

.post-content {
  max-width: 900px;
  margin: 0 auto;
  padding: 0 var(--content-padding-x);
  box-sizing: border-box;
  color: #c9d1d9;
  line-height: 1.72;
}

.post-content h1, .post-content h2, .post-content h3 {
  color: #e6edf3;
  margin-top: 2rem;
  margin-bottom: 0.8rem;
  font-weight: 600;
}

.post-content h2 {
  padding-bottom: 0.4rem;
  border-bottom: 1px solid #30363d;
}

.post-content p {
  margin-bottom: 1rem;
}

.post-content strong {
  color: #e6edf3;
}

.post-content a {
  color: #58a6ff;
}

/* Tables */
.post-content table {
  width: 100%;
  border-collapse: collapse;
  margin: 1.2rem 0 1.6rem;
  font-size: 0.9rem;
  border: 1px solid #30363d;
  border-radius: 8px;
  overflow: hidden;
}

.post-content th {
  background: #161b22;
  color: #e6edf3;
  font-weight: 600;
  padding: 10px 14px;
  text-align: left;
  border-bottom: 2px solid #30363d;
}

.post-content td {
  padding: 10px 14px;
  border-bottom: 1px solid #21262d;
  color: #c9d1d9;
  vertical-align: top;
}

.post-content tr:nth-child(even) td {
  background: rgba(22, 27, 34, 0.5);
}

.post-content tr:hover td {
  background: rgba(56, 139, 253, 0.08);
}

/* Inline code */
.post-content code {
  font-family: 'Fira Code', SFMono-Regular, Consolas, monospace;
  font-size: 0.85em;
  background: rgba(110, 118, 129, 0.2);
  color: #e6edf3;
  padding: 0.15em 0.4em;
  border-radius: 4px;
}

/* Code blocks */
.post-content pre {
  background: #161b22;
  border: 1px solid #30363d;
  border-radius: 8px;
  padding: 16px 18px;
  overflow-x: auto;
  margin: 1rem 0 1.4rem;
  font-size: 0.84rem;
  line-height: 1.55;
}

.post-content pre code {
  background: transparent;
  padding: 0;
  color: #e6edf3;
  font-size: inherit;
}

.post-content .highlight {
  background: #161b22;
  border: 1px solid #30363d;
  border-radius: 8px;
  margin: 1rem 0 1.4rem;
  overflow-x: auto;
}

.post-content .highlight pre {
  border: none;
  margin: 0;
}

/* Rouge syntax highlighting (dark) */
.highlight .k, .highlight .kd, .highlight .kn, .highlight .kp,
.highlight .kr, .highlight .kt { color: #ff7b72; }
.highlight .s, .highlight .s1, .highlight .s2, .highlight .se,
.highlight .sh, .highlight .si, .highlight .sx { color: #a5d6ff; }
.highlight .c, .highlight .c1, .highlight .cm, .highlight .cs { color: #8b949e; font-style: italic; }
.highlight .n, .highlight .na, .highlight .nb, .highlight .nc,
.highlight .nd, .highlight .ni, .highlight .ne, .highlight .nf,
.highlight .nl, .highlight .nn, .highlight .no, .highlight .nt,
.highlight .nv { color: #d2a8ff; }
.highlight .o, .highlight .p { color: #c9d1d9; }
.highlight .m, .highlight .mi, .highlight .mf, .highlight .mh { color: #79c0ff; }

/* Blockquotes */
.post-content blockquote {
  border-left: 3px solid #388bfd;
  padding: 0.4rem 0 0.4rem 1rem;
  margin: 1rem 0;
  color: #8b949e;
  background: rgba(56, 139, 253, 0.05);
  border-radius: 0 6px 6px 0;
}

/* Lists */
.post-content ul, .post-content ol {
  padding-left: 1.5em;
  margin-bottom: 1rem;
}

.post-content li {
  margin-bottom: 0.4rem;
}

/* Horizontal rule */
.post-content hr {
  border: 0;
  border-top: 1px solid #30363d;
  margin: 2rem 0;
}

/* Images / shot wrapper */
.post-content .shot {
  width: min(820px, 100%);
  max-width: 820px;
  margin: 1.25rem auto;
  border-radius: 10px;
  overflow: hidden;
  padding: 1.1rem;
  background: linear-gradient(180deg, rgba(255,255,255,0.02), rgba(255,255,255,0.01));
  box-shadow: 0 12px 30px rgba(2,6,23,0.55), 0 2px 8px rgba(0,0,0,0.45);
}

.post-content .shot figure { margin: 0; }

.post-content .shot img {
  display: block;
  width: 100%;
  height: auto;
  object-fit: contain;
  border-radius: 6px;
}

.post-content figure { margin: 1.2rem 0; }

.post-content figure img {
  display: block;
  width: 100%;
  height: auto;
  border-radius: 6px;
}

.post-content figcaption, .post-content .shot figcaption {
  font-size: 0.88rem;
  color: #8b949e;
  margin-top: 0.6rem;
  text-align: center;
  font-style: italic;
}

@media (max-width: 768px) {
  .post-content {
    padding-left: 0;
    padding-right: 0;
  }

  .post-content .shot {
    max-width: 100%;
    width: 100%;
    margin-left: 0;
    margin-right: 0;
    border-radius: 0;
    padding: 0.7rem var(--content-padding-x);
    box-shadow: 0 6px 15px rgba(2,6,23,0.45), 0 1px 4px rgba(0,0,0,0.3);
  }

  .post-content table {
    display: block;
    overflow-x: auto;
  }

  .post-content pre {
    border-radius: 0;
  }
}
</style>

<div style="text-align:center;margin-bottom:1.5rem;">
  <img src="{{ '/assets/images/moodle-ssrf/moodle-logo.svg' | relative_url }}" alt="Moodle" style="max-width:280px;width:60%;filter:brightness(0.9);">
</div>

# Moodle 5.3.2: authenticated SSRF via file parameter

**Correction note:** I originally presented this as a new vulnerability. The SSRF was already known from prior research; I updated this write-up to credit that work and clarify the contribution here.

During an authenticated pentest against a Moodle instance, I revalidated a known SSRF in the URL Downloader repository. The issue was already publicly documented by [prior research on the Moodle Filepicker SSRF](https://www.exploit-db.com/exploits/47177), including the File Picker image parsing flow, and the blind variant is tracked as CVE-2018-1042. Any logged-in student can pass an arbitrary URL in the `file` parameter of `/repository/repository_ajax.php`, and Moodle's SSRF protection does not stop it in the configuration I tested.

This write-up focuses on the production revalidation and additional impact: arbitrary internal HTTP response read, Apache `server-status` disclosure and the blocklist behavior on upgraded instances.

The issue is CWE-918 (Server-Side Request Forgery) and CWE-1188 (Insecure Default Initialization of Resource), with a CVSS 3.1 score of 9.6 (`AV:N/AC:L/PR:L/UI:N/S:C/C:H/I:H/A:N`). Tested against Moodle 5.3.2 and 4.5 LTS code paths; the same URL Downloader flow is present in supported versions. I reported it to Moodle on 2026-12-16. There is no vendor fix at the time of writing. Research and write-up by Unidade 37 Security Research (Vinicius Vieira, scallop).

| # | Main section |
| --- | --- |
| 1 | Introduction |
| 2 | URL Downloader repository functionality |
| 3 | The file parameter |
| 4 | Why the blocklist does not help |
| 5 | Proof of concept |
| 6 | Production evidence (redacted) |
| 7 | Impact |
| 8 | Fixing it |
| 9 | References |

## Introduction

Moodle is an open source Learning Management System used by schools and universities all over the world. Its URL Downloader repository lets users fetch a file from a URL supplied through the `file` parameter, and it is enabled by default on new installs (`repo_id=6` on a fresh install and `repo_id=5` on the instance I tested).

I ran into this while testing a live production Moodle instance with a student account. Later I reproduced the full chain in a local Moodle 5.3.2 Docker lab. The result is the same in both cases: the `file` parameter reaches URLs it should never reach, and the protection Moodle added for this path either has gaps or is not active at all.

## URL Downloader repository functionality

The URL Downloader repository is the feature behind the file picker's URL downloader source. It is exposed through the AJAX endpoint `/repository/repository_ajax.php` and performs its work through a small set of actions. The actions relevant to this assessment were:

| Action | Server-side path | Role in the assessment |
| --- | --- | --- |
| `list` | `repository_url::get_listing()` -> `parse_file()` -> `DOMDocument::loadHTML()` -> `add_image_to_list()` -> `repository::prepare_list()` | Fetches the attacker HTML, extracts `<img src>`, returns the internal URL and generates `sourcekey` |
| `download` | `repository_ajax.php` validates `sourcekey` -> `repository_url::get_file()` -> `curl::download_one()` -> draft file | Downloads the internal HTTP response into the user's draft area |
| `deletetmpfile` | `repository::delete_tempfile_from_draft($itemid, $filepath, $filename)` | Deletes a file from the current user's draft area; tested with a draft file created during the assessment |
| `overwrite` | `repository::overwrite_existing_draftfile()` | Calls `unserialize_object()` on the stored `source` field |

### Listing files and generating sourcekey

When a user selects the URL Downloader repository, `action=list` calls `repository_url::get_listing()`, which fetches the URL supplied in `file`. When the response is `text/html`, `repository_url::parse_file()` parses it with `DOMDocument::loadHTML()`, extracts every `<img src>` tag and passes the URL to `add_image_to_list()`. That function records the URL in the listing without checking whether it is actually an image, whether it is public, or whether it belongs to the same host. The same parser also extracts URLs from embedded CSS and linked stylesheets.

Before returning the listing, `repository::prepare_list()` creates a `sourcekey` for every item with a `source`:

```php
$file['sourcekey'] = sha1($file['source'] . self::get_secret_key() . sesskey());
```

That `sourcekey` is what `action=download` checks later. This is where the design becomes interesting. The `sourcekey` is not a capability token for an approved external resource. It is an integrity hash over the source string, the site secret and the current session. If I can make the listing endpoint return an internal URL, Moodle itself computes the valid `sourcekey` for that URL.

### Downloading files

`action=download` verifies the `sourcekey`, calls `repository_url::get_file($source)`, downloads the URL with Moodle's `curl` class and stores the response in the authenticated user's draft area. `draftfile.php` then serves the stored response back to the user. This is the normal download flow of the repository. The security problem is that `source` is not restricted to external images or public hosts once it appears in a listing.

### Delete and overwrite actions

`repository_ajax.php` has no generic `delete` action; the delete action is `deletetmpfile`. It does not deserialize user input. It only calls `$fs->get_file()` scoped to the current user's draft area and then `$file->delete()`. A live test against a draft file created during the assessment returned `true` on the first delete and `false` on the second; no serialized payload was processed.

The only repository paths I found that deserialize a stored `source` field are `overwrite_existing_draftfile()` and `update_draftfile()`. Both use `unserialize_object()`, which calls `unserialize($input, ['allowed_classes' => [stdClass::class]])`. Arbitrary classes are not instantiated, so PHP object injection or a POP chain is not available. `file_storage::unpack_reference()` uses `unserialize_array()`, which also restricts objects. No deserialization vulnerability was found in the delete path.

### What the feature can and cannot read

The functionality gives arbitrary internal HTTP response read, not arbitrary local file read. I could fetch any HTTP or HTTPS resource reachable from the Moodle server if I could place it in a listing and obtain a `sourcekey`, including the staging Moodle pages and `/server-status`.

Local file read is blocked by Moodle's `curl` class, which restricts `CURLOPT_PROTOCOLS` and `CURLOPT_REDIR_PROTOCOLS` to HTTP and HTTPS. The listing trick returns a `sourcekey` for `file:///etc/passwd`, but `action=download` fails with `Protocol "file" disabled`. `php://` wrappers fail, redirects to `file://` are rejected, and Apache path traversal variants return `404`. A filtered SecLists `quickhits.txt` and `common.txt` scan of 220 docroot paths found no readable secrets; existing files such as `composer.json`, `composer.lock`, `README.md` and `lib/upgrade.txt` return `403 Forbidden`.

## The file parameter

The AJAX endpoint `/repository/repository_ajax.php?action=list` takes a user controlled `file` parameter:

```http
POST /repository/repository_ajax.php?action=list&repo_id=6 HTTP/1.1
Host: <hostname>
Content-Type: application/x-www-form-urlencoded
Cookie: MoodleSession=<session>

sesskey=<sesskey>&repo_id=6&ctx_id=1&file=http://169.254.170.2/v2/credentials/
```

The value goes through the URL Downloader repository without any destination host or IP check:

1. `repository/repository_ajax.php` (`action=list`) calls `$repo->get_listing($req_path, $page)`.
2. `repository/url/lib.php` reads `optional_param('file', '', PARAM_RAW)` in `repository_url::__construct()` and stores it in `$this->file_url`.
3. `repository_url::get_listing()` validates the URL syntax with `clean_param($this->file_url, PARAM_URL)`. That only checks the format, there is no host or IP allowlist. It then calls `$this->parse_file(null, $this->file_url, $ret, true)`.
4. `repository_url::parse_file()` creates `new curl(['proxy' => true])` with `CURLOPT_FOLLOWLOCATION => true` and `CURLOPT_MAXREDIRS => 3`, then calls `$curl->head($url)` and `$curl->get($info['url'])`.

The relevant part of `repository/url/lib.php` looks like this:

```php
public function __construct($repositoryid, $context = SYSCONTEXTID, $options = array()){
    ...
    $this->file_url = optional_param('file', '', PARAM_RAW);
    $this->file_url = $this->escape_url($this->file_url);
}

public function get_listing($path='', $page='') {
    ...
    $this->file_url = clean_param($this->file_url, PARAM_URL);
    ...
    $this->parse_file(null, $this->file_url, $ret, true);
    return $ret;
}

protected function parse_file($baseurl, $relativeurl, &$list, $mainfile = false) {
    ...
    $curl = new curl(['proxy' => true]);
    $curl->setopt([
        'CURLOPT_FOLLOWLOCATION' => true,
        'CURLOPT_MAXREDIRS' => 3,
    ]);
    $msg = $curl->head($url);
    ...
}
```

The only thing protecting this path is `curl_security_helper`. The next part explains why that fails.

## Why the blocklist does not help

### The default list is incomplete

The default `curlsecurityblockedhosts` value in `admin/settings/security.php` blocks `169.254.169.254` as a single IP instead of the whole `169.254.0.0/16` range. Other cloud metadata endpoints are not in the list at all:

| Endpoint | Cloud provider | Service | Impact |
| --- | --- | --- | --- |
| `169.254.170.2` | AWS | ECS Task Metadata v2 | IAM credentials via `/v2/credentials/` |
| `169.254.170.23` | AWS | EKS Pod Identity | Pod IAM role credentials |
| `168.63.129.16` | Azure | Wire Server | VM configuration, certificates |
| `100.100.100.200` | Alibaba | ECS Metadata | Instance credentials |

Moodle's own HTTP Security documentation describes `169.254.169.254` as the metadata address used by AWS and some other providers. The intent to block cloud metadata is clearly there. But an admin who follows that documentation and saves the recommended defaults still ends up vulnerable through the `file` parameter.

Alternate numeric IP encodings such as decimal, hex, octal, IPv6-mapped addresses and DNS aliases were normalized and blocked by `curl_security_helper` in the lab. The bypass is not an encoding trick: it comes from the destinations missing from the default blocklist and from upgraded instances where the blocklist is not configured at all.

### Upgraded instances have no blocklist at all

`curlsecurityblockedhosts` and `curlsecurityallowedport` are only written to the database during a fresh install, through `admin_apply_default_settings()` in `lib/installlib.php`. There is no migration for them in `lib/db/upgrade.php`.

On an instance that was upgraded from a pre-4.5 version:

- `$CFG->curlsecurityblockedhosts` is unset
- `$CFG->curlsecurityallowedport` is unset
- `curl_security_helper.is_enabled()` returns `false`
- the `file` parameter can reach all internal IPs, all cloud metadata endpoints and all TCP ports

There is no warning, no notification and no admin check. The production instance I tested was an upgraded production Moodle install with an empty blocklist, so `curl_security_helper` was not doing anything there either.

## Proof of concept

I ran everything against a local Moodle 5.3.2 Docker lab with a mock AWS ECS metadata service on `169.254.170.2` and Redis on `172.29.0.6:6379`. The screenshots below show the requests in Burp Suite.

### 1. Listing the internal page

On an upgraded instance `curl_security_helper` is disabled. I pointed `file` at an internal HTML page containing an `<img>` tag for `http://169.254.170.2/v2/credentials/`. Moodle parsed the page and returned the internal source URL and its `sourcekey`.

<figure class="responsive">
  <img src="{{ '/assets/images/moodle-ssrf/01-burp-ssrf-file-list-internal.png' | relative_url }}" alt="Burp Repeater: file parameter lists the internal source and sourcekey">
  <figcaption>file parameter lists the internal source and sourcekey</figcaption>
</figure>

### 2. Downloading it into the draft area

With the `source` and `sourcekey` from the previous response, `action=download` pulls the ECS metadata endpoint into the user's draft area as `ecs-creds-final.json`.

<figure class="responsive">
  <img src="{{ '/assets/images/moodle-ssrf/02-burp-ssrf-file-download.png' | relative_url }}" alt="Burp Repeater: action=download returns the draftfile URL">
  <figcaption>action=download returns the draftfile URL</figcaption>
</figure>

### 3. Reading the credentials

The draftfile URL returns the full IAM credentials JSON, including `AccessKeyId`, `SecretAccessKey`, `Token` and `RoleArn`.

<figure class="responsive">
  <img src="{{ '/assets/images/moodle-ssrf/03-burp-ssrf-file-credentials.png' | relative_url }}" alt="Burp Repeater: draftfile returns the AWS ECS IAM credentials">
  <figcaption>draftfile returns the AWS ECS IAM credentials</figcaption>
</figure>

### 4. Reaching internal Redis and testing the blocklist

The same `file` parameter reached Redis on `172.29.0.6:6379` and returned `Empty reply from server`. With the default `curlsecurityblockedhosts` value active, `file=http://169.254.169.254/latest/meta-data/` returned "The URL is blocked.", but `file=http://169.254.170.2/nope` was not blocked and reached the mock ECS metadata server. The default list only blocks `169.254.169.254`, not `169.254.0.0/16`.

<figure class="responsive">
  <img src="{{ '/assets/images/moodle-ssrf/06-burp-blocklist-bypass.png' | relative_url }}" alt="Burp Repeater: 169.254.170.2 allowed despite the default blocklist">
  <figcaption>169.254.170.2 allowed despite the default blocklist</figcaption>
</figure>

## Production evidence (redacted)

I confirmed the same behavior during an authenticated assessment against a live production Moodle instance. The target was an upgraded install behind an Akamai WAF, so this was not just a lab replay: I had to work with a live student session, real internal services and a WAF that inspected request bodies. Sensitive hostnames, session values and source keys are redacted in red in the screenshots below.

The first useful signal came from `action=list`. I pointed `file` at an internal page and watched what Moodle returned. Instead of blocking the request, Moodle fetched the page and returned an internal file listing with a valid `sourcekey`:

<figure class="responsive">
  <img src="{{ '/assets/images/moodle-ssrf/07-burp-production-ssrf-list-redacted.png' | relative_url }}" alt="Production validation: file parameter lists the internal host and returns a source key (redacted)">
  <figcaption>file parameter lists the internal host and returns a source key (redacted)</figcaption>
</figure>

That `sourcekey` was the piece I needed for the next step. I pointed `file` at an internal admin path and sent the same listing request. This time the response JSON `error` field carried the internal HTTP response headers, including `Set-Cookie` and `Location`. The server was not only reaching the internal host, it was handing back the internal response metadata.

With the `source` and `sourcekey` from the first response, I moved to `action=download`. Moodle fetched the internal file, saved it in the authenticated user's draft area and returned the draftfile URL:

<figure class="responsive">
  <img src="{{ '/assets/images/moodle-ssrf/09-burp-production-ssrf-exfil-redacted.png' | relative_url }}" alt="Production validation: internal file fetched and written to the authenticated user's draft area (redacted)">
  <figcaption>internal file fetched and written to the authenticated user's draft area (redacted)</figcaption>
</figure>

One obstacle on production was the Akamai WAF inspecting request bodies. Sending the `file` parameter directly was blocked, so I prepended a 512 KB `pad` parameter before `file=`. The oversized body went over the inspection limit and the request passed:

```http
pad=XXXX...(512KB)&sesskey=<sk>&repo_id=5&ctx_id=1&file=http://127.0.0.1/
```

From there the SSRF was full read. Responses from internal services came back in the JSON `error` field. A port scan through the `file` parameter showed SSH, SMTP, HTTP, HTTPS, MySQL and Redis open on `127.0.0.1`.

### Reaching internal services on production

Once the `file` parameter was working, I used it as a small internal scanner. Pointing `file` at loopback ports and reading the JSON `error` field showed HTTP on port 80 returning `303 See Other` headers, MySQL on port 3306 returning `Received HTTP/0.9 when not allowed`, and Redis on port 6379 returning `Empty reply from server`. The scan also reached SSH, SMTP and HTTPS.

| Port | Service | Response observed |
| --- | --- | --- |
| 22 | SSH | `Received HTTP/0.9 when not allowed` |
| 25 | SMTP | `Received HTTP/0.9 when not allowed` |
| 80 | HTTP | `HTTP/1.1 303 See Other` with internal headers |
| 443 | HTTPS | TLS certificate name mismatch |
| 3306 | MySQL | `Received HTTP/0.9 when not allowed` |
| 6379 | Redis | `Empty reply from server` |

### Escalation: arbitrary internal HTTP read and server-status disclosure

The redirect from `http://127.0.0.1/` pointed to the internal staging Moodle vhost. That host was also reachable directly through the `file` parameter, and it gave me a way to turn the listing behavior described earlier into a raw internal HTTP read.

The key was the `<img src>` handling in `repository_url::parse_file()` and the `sourcekey` generated by `repository::prepare_list()`. The listing endpoint accepted an attacker-controlled image URL without checking the destination, and then signed that URL with a valid sourcekey. I used a public echo endpoint to return an HTML page with an `<img src="http://127.0.0.1/server-status">` tag. Moodle parsed the tag, returned the internal URL in list, and generated the matching sourcekey. The download action then fetched the internal URL and saved the response in the draft area.

The chain from the `Location` header to `server-status` was:

1. Request `http://127.0.0.1/` through `file`. The `303 See Other` response carries a `Location` header pointing to the internal staging Moodle vhost (redacted).
2. Follow that staging vhost through `file`. Its HTML pages are reachable from the production server.
3. Return an HTML page with an `<img src="http://127.0.0.1/server-status">` tag and call `action=list`. Moodle parses the tag and returns `http://127.0.0.1/server-status` with a valid `sourcekey`.
4. Call `action=download` with that `source` and `sourcekey`. Moodle saves the internal `server-status` response as `server-status.html` in the draft area, and the draftfile URL returns it.

This turns the SSRF into arbitrary internal HTTP response exfiltration, not just a connection check. Using the public echo endpoint to generate the `sourcekey` for `http://127.0.0.1/server-status`:

<figure class="responsive">
  <img src="{{ '/assets/images/moodle-ssrf/13-burp-production-ssrf-arbitrary-sourcekey-redacted.png' | relative_url }}" alt="Production validation: internal URL listed as an image, generating a valid sourcekey for http://127.0.0.1/server-status (redacted)">
  <figcaption>internal URL listed as an image, generating a valid sourcekey for server-status (redacted)</figcaption>
</figure>

The download action then saved the internal response in the user's draft area:

<figure class="responsive">
  <img src="{{ '/assets/images/moodle-ssrf/14-burp-production-ssrf-arbitrary-download-redacted.png' | relative_url }}" alt="Production validation: arbitrary internal URL downloaded into the user draft area (redacted)">
  <figcaption>arbitrary internal URL downloaded into the user draft area (redacted)</figcaption>
</figure>

When I opened the saved file, I was looking at the Apache `server-status` page from the shared web server. It listed multiple vhosts, including the production and staging Moodle instances, plus active requests with client IPs, methods, paths and Moodle `sesskey` values from other sessions:

<figure class="responsive">
  <img src="{{ '/assets/images/moodle-ssrf/16-burp-production-ssrf-server-status-sesskey-redacted.png' | relative_url }}" alt="Production validation: downloaded Apache server-status page exposes active requests and Moodle sesskey values from other sessions (redacted)">
  <figcaption>Apache server-status page exposes active requests and sesskey values from other sessions (redacted)</figcaption>
</figure>

The leaked `server-status` data included the Apache and OpenSSL versions, server uptime and traffic counters, multiple vhosts, active client IPs, and active Moodle requests containing `sesskey` values from other users.

## Impact

So what can an authenticated student actually do with this? The answer depends on how the Moodle instance was deployed.

On an upgraded instance, `curl_security_helper` is effectively absent. The `file` parameter becomes a general-purpose HTTP client running inside the Moodle server. I used it to scan loopback ports, read internal response headers, download arbitrary internal HTTP responses and pull the Apache `server-status` page into a draft file. The same primitive can reach internal admin panels, metadata services and other HTTP services that are only supposed to be reachable from the server itself. The production test confirmed this path.

On a fresh install with the default blocklist active, the protection is present but incomplete. It blocks `169.254.169.254`, yet leaves `169.254.170.2`, `169.254.170.23`, `168.63.129.16` and `100.100.100.200` reachable. When the workload exposes one of those metadata endpoints, the same authenticated student can request the cloud metadata URL through `file` and read the response through the repository listing and download flow. The lab reproduced the full credential path against a mock ECS metadata service; production metadata endpoints did not return credentials in this assessment.

On production, the `server-status` exposure also leaks operational data that extends the attack surface. The saved output enumerated at least six vhosts on the shared Apache server: the production Moodle instance, the staging Moodle vhost from the `Location` header, and four other LMS/course portals. It also exposed active `sesskey` values in query strings. The `sesskey` is a CSRF token bound to the session; I verified that it does not authenticate a request without the matching `MoodleSession` cookie, but its presence in `server-status` means any student with this SSRF can harvest CSRF tokens for every concurrent session on the server.

The AWS metadata credential theft (`169.254.170.2`) was validated in the local lab but could not be reproduced on the production target: `169.254.169.254` returned `404` from a middleware layer, and the other metadata IPs timed out. What was confirmed on production is the authenticated SSRF via the file parameter, the missing blocklist on the upgraded instance, and the `server-status` information disclosure.

The real impact is not a single request or a single leaked header. It is the loss of the boundary between the Moodle application and the network behind it. An authenticated student account, which is often the lowest privilege role on the platform, can turn the server into an internal HTTP client and use its position to reach services and cloud metadata that are not meant to be exposed to end users.

CVSS 3.1: 9.6 Critical, `CVSS:3.1/AV:N/AC:L/PR:L/UI:N/S:C/C:H/I:H/A:N`

## Fixing it

1. Validate the `file` parameter at request time. Check the resolved destination host or IP against the blocklist before the request and again after every redirect, or disable `CURLOPT_FOLLOWLOCATION` in `repository_url`.
2. Make `curl_security_helper` safe by default. It should enforce protection even when `curlsecurityblockedhosts` is unset, so an upgraded instance cannot silently run without SSRF protection.
3. Expand the default blocklist. Replace `169.254.169.254` with `169.254.0.0/16` and add `168.63.129.16`, `100.100.100.200`, `fd00:ec2::/32` and `fe80::/10`.
4. Add an upgrade migration in `lib/db/upgrade.php` that populates `curlsecurityblockedhosts` and `curlsecurityallowedport` when they are not set.
5. Backport the fix to Moodle 4.5 LTS, which is supported until November 2027.
6. As a workaround, disable the URL Downloader repository if it is not needed, or manually add `169.254.0.0/16`, `168.63.129.16` and `100.100.100.200` under Site administration > Security > HTTP Security and save. On upgraded instances, open HTTP Security and click Save changes to initialize the blocklist.

## References

- [CWE-918](https://cwe.mitre.org/data/definitions/918.html)
- [CWE-1188](https://cwe.mitre.org/data/definitions/1188.html)
- [Moodle HTTP Security docs](https://docs.moodle.org/503/en/HTTP_security)
- [Moodle security report](https://moodle.org/security/report/)
- [Moodle source (repository_ajax.php)](https://github.com/moodle/moodle/blob/main/public/repository/repository_ajax.php)
- [Moodle source (repository/url/lib.php)](https://github.com/moodle/moodle/blob/main/public/repository/url/lib.php)

---

*Unidade 37 Security Research, Vinicius Vieira (scallop)*
