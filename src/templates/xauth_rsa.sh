#!/bin/bash
# shellcheck disable=SC1091,SC2034,SC2148,SC1083,SC2001,SC2076,SC2005,SC1090,SC2053,SC2153,SC2046
cat <<EOL
connections {
    conn-xauth_rsa : template-conn {
	
		aggressive = $Y_XAUTH_RSA_AGGRESSIVE
		version = 1

		local-rsa : template-local {
		}
		remote-rsa {
			auth = pubkey
			# only accept client certificates issued by the container CA, not by any other CA in x509ca (ISRG roots, ...)
			cacerts = caCert.pem
			# uncomment these 2 following lines if you want to attach a specific certificate to this connection
			# certs = clientCert.pem
			# id = "$Y_CERT_REMOTE_ID"
		}
		remote-xauth {
			auth = ${Y_XAUTH_RSA_REMOTE_AUTH:-xauth}
		}
		children {
			child-xauth_rsa : template-child {
			}
		}
	}
}

secrets {
	xauth-xauth_rsa1 {
		id = $Y_XAUTH_RSA_USERNAME
		secret = $Y_XAUTH_RSA_PASSWORD
	}
}
EOL
