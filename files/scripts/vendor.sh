#!/bin/bash
set -euxo pipefail

install -Dpm 0755 "/tmp/files/vendor/mkbootimg/mkbootimg.py" /usr/libexec/armada/mkbootimg.py
install -Dpm 0755 "/tmp/files/vendor/mkbootimg/gki/generate_gki_certificate.py" /usr/libexec/armada/gki/generate_gki_certificate.py
sha256sum -c <<'EOF'
37d84b3d162e0bc62e36c1f4e1c63c85ea0caa9f29be023eb2f8efe006ad948c  /usr/libexec/armada/mkbootimg.py
1bb1feec68a13da18d581aa2c631798f86f6bc10b55d587b2dd31446a0f8a203  /usr/libexec/armada/gki/generate_gki_certificate.py
EOF

for source in /usr/share/armada/ssc/*/SOURCE; do
    [ -e "${source}" ] || continue
    hashes=$(sed -n 's/^adsp_sha256=//p' "${source}")
    [[ -n ${hashes} ]] || {
        echo "ERROR: ${source} records no ADSP firmware hashes" >&2
        exit 1
    }
    for entry in ${hashes}; do
        firmware="/usr/lib/firmware/${entry%%:*}"
        shipped=$(sha256sum "${firmware}" 2>/dev/null | cut -d' ' -f1)
        [[ ${shipped} == "${entry#*:}" ]] || {
            echo "ERROR: ${source} was captured with a different ${firmware}" >&2
            exit 1
        }
    done
done

chmod 0755 /usr/libexec/armada/*
chmod 0755 /usr/bin/armada-power
