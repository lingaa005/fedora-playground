FROM fedora:latest

RUN dnf -y update && \
    dnf -y install httpd vsftpd openssh-server && \
    dnf clean all

# Create users
RUN useradd testuser && echo "testuser:test123" | chpasswd
RUN echo "root:root123" | chpasswd

# Enable anonymous FTP
RUN sed -i 's/^anonymous_enable=NO/anonymous_enable=YES/' /etc/vsftpd/vsftpd.conf && \
    echo "anon_root=/var/ftp" >> /etc/vsftpd/vsftpd.conf

# Enable SSH root login
RUN echo "PermitRootLogin yes" >> /etc/ssh/sshd_config

# Generate SSH host keys during build
RUN ssh-keygen -A

# Simple web page
RUN echo "<h1>Windows Podman Nmap Lab</h1>" > /var/www/html/index.html

EXPOSE 21 22 80

CMD ["/bin/bash", "-c", "httpd -DFOREGROUND & vsftpd & /usr/sbin/sshd -D"]
