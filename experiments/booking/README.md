# حجزين على نفس الميعاد

محتاج MySQL (InnoDB) على 127.0.0.1:33999، قاعدة تجريبية مؤقتة:

    mysqld --initialize-insecure --datadir=./tmp-data
    mysqld --datadir=./tmp-data --port=33999 --bind-address=127.0.0.1 --mysqlx=0
    php booking.php 10
