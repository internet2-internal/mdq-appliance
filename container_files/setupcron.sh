#!/bin/bash
CRONFILE=/usr/local/bin/mdq-cron

#build crontab file with random start time between midnight and 4:59am
echo "#refresh source metadata and re-sign entities" > ${CRONFILE}
echo $(expr $RANDOM % 59) $(expr $RANDOM % 4) "* * * /usr/local/bin/genMD.sh >> /var/log/cron.log 2>&1" >> ${CRONFILE}
chmod 644 ${CRONFILE}

#install crontab
crontab ${CRONFILE}

#create cron logfile
touch /var/log/cron.log

