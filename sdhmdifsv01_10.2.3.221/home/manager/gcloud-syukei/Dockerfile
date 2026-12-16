FROM google/cloud-sdk

COPY --chown=root:root ./dwh-prd.json /tmp/dwh-prd.json
COPY ./start.sh /tmp/
RUN mkdir -p /usr/local/gcscopy
COPY ./startup.sh /usr/local/gcscopy
RUN cd /usr/local/gcscopy && \
chmod +x startup.sh
#ENTRYPOINT ["start.sh"]
ENTRYPOINT /tmp/start.sh && tail -f /dev/null
#CMD ["tail" "-f" "/dev/null"]
