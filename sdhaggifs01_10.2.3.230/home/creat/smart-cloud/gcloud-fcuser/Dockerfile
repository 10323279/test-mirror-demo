FROM google/cloud-sdk

COPY --chown=root:root ./feisty-nectar-240706-b522b149a58a.json /tmp/feisty-nectar-240706-b522b149a58a.json
COPY ./start.sh /tmp/
RUN mkdir -p /usr/local/fcuser
COPY ./getpoddata.sh /usr/local/fcuser/

RUN mkdir -p /RCV/FCUSER

#権限
RUN chmod -R 755 /RCV/FCUSER

#ENTRYPOINT ["start.sh"]
ENTRYPOINT /tmp/start.sh && tail -f /dev/null
#CMD ["tail" "-f" "/dev/null"]
