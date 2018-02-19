#!/bin/bash
#
#
# generate signing key/certificate and update build.properties (if already present, then has been provided by container ops)
if [[ ! -f /keys/mda-signing.key ]] || [[ ! -f /keys/mda-signing.crt ]]; then
  export SGNPWD=$(uuidgen)
  openssl genrsa -aes128 -passout env:SGNPWD -out /keys/mda-signing.key 2048
  echo "sign.uk.keyPassword=${SGNPWD}" >> /mda/inc/inc-meta/build.properties
  openssl req -key /keys/mda-signing.key -passin env:SGNPWD -nodes -x509 -days 3650 -out /keys/mda-signing.crt -subj ${CERTGEN_MDQSIGN_SUBJECT}
fi

# generate SSL key/certificate, if they do not exist
if [[ ! -f /etc/pki/tls/private/mda-signing-ssl.key ]] || [[ ! -f /etc/pki/tls/certs/mda-signing-ssl.crt ]]; then
  openssl genrsa -out /etc/pki/tls/private/mda-signing-ssl.key 2048
  openssl req -key /etc/pki/tls/private/mda-signing-ssl.key -nodes -x509 -days 3650 -out /etc/pki/tls/certs/mda-signing-ssl.crt -subj ${CERTGEN_WWW_SUBJECT}
fi

#now that the key is present, do initial population of metadata
/usr/local/bin/genMD.sh
if [ $? -eq 0 ]; then
  echo "Metadata generation process successful."
  # launch supervisord
  /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
else
  echo "Metadata generation process failed."
  exit 1
fi
