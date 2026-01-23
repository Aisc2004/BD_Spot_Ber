#configuração da conexão para o acesso ao banco de dados
datas_connection = (
        "Driver={ODBC Driver 17 for SQL Server};" #a -> ltere o driver, caso necessário
        "Server=;" # -> coloque aqui o seu hostname
        "Database=BD_Spot_Per;" #-> verifique o nome do banco de dados
        "Trusted_Connection=yes;"
        )       