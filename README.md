<h3>Internet2 MDQ Appliance</h3>

This CentOS-based container provides an InCommon Per-Entity Metadata server.

It downloads, validates, and verifies the InCommon aggregate, then creates per-entity metadata files and digitally signs them using a key/cert that is generated dynamically on the first run, unless already present (as a result of a container orchestration system, etc).<br />  
The generated self-signed certs (signing + www), if used, are 10-year certificates and you can control the subject of the certificates by setting the following 2 environment variables:<br />
<b>CERTGEN_MDQSIGN_SUBJECT</b><br />
default: /C=US/ST=State/L=City/O=OrgName/CN=mdqsigning.example.org<br />
<b>CERTGEN_WWW_SUBJECT</b><br />
default: /C=US/ST=State/L=City/O=OrgName/CN=mdqweb.example.org<br />

It can be run with the following command (on a docker-enabled linux host):<br />
<i>docker run -d -p 443:443 tier/mdq-appliance</i>

The container will listen on port 443 (https).

The signing cert is available from <i>/cert</i>.

The container will take a few minutes to start on the initial launch.  Watch the logs for the message "Metadata generation complete." (or watch the Docker health status)

Per-entity metadata is automatically updated nightly (job time is randomized on container build between midnight and 5am).

To have the container sign metadata using your own key/cert, overlay the following 3 files at run-time:
<ul>
  <li><i>/keys/mda-signing.key</i></li>
<li><i>/keys/mda-signing.crt</i></li>
<li><i>/mda/inc/inc-cert/build.properties</i> (copy from existing repo and include the key's password in the 'sign.uk.keyPassword' property)</li>
  </ul>

To have the container use your own SSL certificate (should be different than the signing cert/key), overlay the following 2 files at run-time:
<ul>
  <li><i>/etc/pki/tls/private/mda-signing-ssl.key</i>  (should not be password-protected) </li>
  <li><i>/etc/pki/tls/certs/mda-signing-ssl.crt</i></li>
</ul>
  
You can test the server with the following curl commands:

The entire aggregate:<br />
curl -k -I https://127.0.0.1/entities

The entire aggregate, with compression:<br />
curl -k -I -H "Accept-Encoding: gzip" https://127.0.0.1/entities

A specific entity via the URLencoded entityID (picked at random):<br />
curl -k -I https://127.0.0.1/entities/http%3A%2F%2Fadfs.amolf.nl%2Fadfs%2Fservices%2Ftrust

A specific entity via the URLencoded entityID, with compression:<br />
curl -k -I -H "Accept-Encoding: gzip" https://127.0.0.1/entities/http%3A%2F%2Fadfs.amolf.nl%2Fadfs%2Fservices%2Ftrust

A specific entity via the SHA1 hash of the entityID:<br />
curl -k -I https://127.0.0.1/entities/%7Bsha1%7D3e00cf93cb2ce85618e4a448060124021fae9cfc

A specific entity via the SHA1 hash of the entityID, with compression:<br />
curl -k -I -H "Accept-Encoding: gzip" https://127.0.0.1/entities/%7Bsha1%7D3e00cf93cb2ce85618e4a448060124021fae9cfc

The certificate to be used for verification of the signatures on the per-entity metadata:<br />
curl -k -I https://127.0.0.1/cert
