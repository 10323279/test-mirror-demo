FROM google/cloud-sdk

COPY --chown=root:root ./dwh-prd.json /tmp/dwh-prd.json
COPY ./start.sh /tmp/

RUN mkdir -p /usr/local/cloud
COPY ./startcloudshell.sh /usr/local/cloud/
COPY ./gcstocloud.sh /usr/local/cloud/

#ENTRYPOINT ["start.sh"]
ENTRYPOINT /tmp/start.sh && tail -f /dev/null
#CMD ["tail" "-f" "/dev/null"]

