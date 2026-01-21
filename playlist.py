import pyodbc
from connect import datas_connection

class Gerenciador_de_Plalists():
    def __init__(self):
        try:
            self.connection = pyodbc.connect(datas_connection)
            self.cursor = self.connection.cursor()
            print('Conexão Estabelecida')
        except Exception as e:
            print(f"Erro detalhado: {e}")
        print()

    def criar_playlist(self):
        self.cod = int(input('Código da playlist: '))
        self.nome_pl = input('Nome da playlist: ')
        self.data_criacao = input('Data (dd/mm/aaaa): ')
        self.tempo_exec = int(input('tempo de execução: '))

        self.criar_pl = """INSERT INTO Playlists (cod_pl, nome, data_criacao, tempo_exec) VALUES (?, ?, ?, ?)"""

        try:
            self.cursor.execute(self.criar_pl, (self.cod, self.nome_pl, self.data_criacao, self.tempo_exec))
            self.connection.commit()
            print(f'CRIADA: {self.nome_pl}')
        except Exception as e:
            print(f"Erro detalhado: {e}")
    
    def adicionar_faixas(self):
        self.listar_albuns = """
            select cod_album, gravadora, meio_fisico, descricao 
            from album
            """

        self.cursor.execute(self.listar_albuns)
    
        print(f"{'Cód':<5} | {'Gravadora':<30} | {'Meio':<10} | {'Descrição'}")
        print("-" * 60)

        for linha in self.cursor.fetchall():
            print(f"{linha.cod_album:<5} | {linha.gravadora:<30} | {linha.meio_fisico:<10} | {linha.descricao}")

        resposta = input('Informe o código do álbum: ')

        listar_faixas = """
            SELECT f.num_da_faixa, f.descricao
            FROM faixa f
            WHERE f.cod_album_faixa = ?
            ORDER BY f.num_da_faixa
            """

        self.cursor.execute(listar_faixas, (resposta,))
        self.faixas = self.cursor.fetchall()

        print(f"\n--- Faixas do Álbum {resposta} ---")
        if not self.faixas:
            print("Nenhuma faixa encontrada para este álbum.")
        else:
            for f in self.faixas:
                print(f"Faixa {f.num_da_faixa}: {f.descricao}")
        print()

        self.cod_playlist = int(input('Informe o codigo da playlist: '))
        self.cod_faixa = int(input('Informe o codigo da faixa: '))
        self.num_faixa = int(input('Informe o numero da faixa: '))
        self.meio_fiz_faixa = input('Informe o meio físico: ')
        self.data_tocada = input('Data: ')
        self.vezes_tocada = int(input('número de vezes tocada:'))

        add_faixa_playlist = """
            INSERT INTO Faixa_Play 
            (cod_pl_faixa_play, cod_faixa_faixa_play , num_da_faixa_faixa_play, meio_fis_faixa_faixa_play, data_ult_vez_tocada, num_vezes_tocada) 
            VALUES (?, ?, ?, ?, ?, ?)
            """

        try:
            self.cursor.execute(add_faixa_playlist, (self.cod_playlist, self.cod_faixa, self.num_faixa, self.meio_fiz_faixa, self.data_tocada, self.vezes_tocada))
            self.connection.commit()
            print(f'FAIXA ADICIONADA')
        except Exception as e:
            print(f"Erro detalhado: {e}")

    def exibir_pl(self):
          self.exibir_pl = """select * from Playlists"""
          self.cursor.execute(self.exibir_pl)
    
          print(f"{'Cód':<5} | {'Nome Playlist':<15} | {'Data':<25} | {'Tempo de Execução' :<10}")
          print("-" * 60)
    
          for linha in self.cursor.fetchall():
                data_str = str(linha.data_criacao)
                print(f"{linha.cod_pl:<5} | {linha.nome:<30} | {data_str:<20} | {linha.tempo_exec:<10}")

    def manutencao_playlist(self):
        print('[1] Adicionar Faixa')
        print('[2] Deletar Faixa')
        self.add_or_delete = input('Informe a opção: ')

        if self.add_or_delete == '1':
            self.adicionar_faixas()
        elif self.add_or_delete == '2':
            self.exibir_pl()

            self.escolha_pl = input('Informe o código da playlist que deseja alterar: ')
            self.cod_f = input('Informe o código da faixa: ')
            self.num_f = input('Informe o número da faixa: ')

            self.delete_faixa = """
            delete from Faixa_Play
            where cod_faixa_faixa_play = ? and num_da_faixa_faixa_play = ? and cod_pl_faixa_play = ?"""
        else:
            print('não encontrado')
        
        try:
            if self.add_or_delete == '2':
                self.cursor.execute(self.delete_faixa, (int(self.cod_f), int(self.num_f), int(self.escolha_pl)))
                self.connection.commit()
                print('faixa removida')
            
        except Exception as e:
            print(f"Erro detalhado: {e}")

    def consultas(self):
        print('[1] Listar álbuns com preço de compra maior que a média do preço dos álbuns')
        print('[2] Listar nome da gravadora com maior número de playlists que possuem pelo uma faixa composta pelo compositor Dvorack.')
        print('[3] Listar nome do compositor com maior número de faixas nas playlists existentes')
        print('[4] Listar playlists, cujas faixas (todas) têm tipo de composição “Concerto” e período “Barroco"')

        self.opcao = input('Informe a opção: ')

        if self.opcao == '1':
            self.consulta_preco = """
            select cod_album, gravadora, pr_comp
            from Album 
            where pr_comp > (select avg(pr_comp) from album)
            """
            try:
                self.cursor.execute(self.consulta_preco)
                self.resultados = self.cursor.fetchall()

                if not self.resultados:
                    print('Nenhum álbum encontrado acima da média.')
                else:
                    print(f"\n{'Cód':<5} | {'Gravadora':<20} | {'Preço':<10}")
                    print("-" * 40)
                    for linha in self.resultados:
                        print(f"{linha.cod_album:<5} | {linha.gravadora:<20} | {linha.pr_comp:<10}")
                        print()

            except Exception as e:
                print(f"Erro na consulta: {e}")

        elif self.opcao == '2':
            self.consulta_dvorack = """
            select g.nome as nome_gravadora, count(distinct p.cod_pl) as qtde_playlists
            from Compositor c inner join Faixa_Comp fc inner join Playlists p inner join Faixa_Play fp inner join faixa f inner join Album al inner join Gravadora g   
            on al.cod_grav_album=g.cod_grav
            on f.cod_album_faixa=al.cod_album
            on fp.cod_faixa_faixa_play=f.cod_faixa and fp.num_da_faixa_faixa_play=f.num_da_faixa
            on p.cod_pl=fp.cod_pl_faixa_play
            on fc.cod_faixa_faixa_comp=f.cod_faixa and fc.num_da_faixa_faixa_comp=f.num_da_faixa
            on c.cod_compositor=fc.cod_compositor_faixa_comp
            where c.nome = 'Dvorack'
            group by g.nome
            having count(distinct p.cod_pl) >= all      
            (select count(distinct p.cod_pl) as 'qtde_playlists'
            from Compositor c inner join Faixa_Comp fc inner join Playlists p inner join Faixa_Play fp inner join faixa f inner join Album al inner join Gravadora g   
            on al.cod_grav_album=g.cod_grav
            on f.cod_album_faixa=al.cod_album
            on fp.cod_faixa_faixa_play=f.cod_faixa and fp.num_da_faixa_faixa_play=f.num_da_faixa
            on p.cod_pl=fp.cod_pl_faixa_play
            on fc.cod_faixa_faixa_comp=f.cod_faixa and fc.num_da_faixa_faixa_comp=f.num_da_faixa
            on c.cod_compositor=fc.cod_compositor_faixa_comp
            where c.nome = 'Dvorack'
            group by g.nome)    
        
"""
            try:
                self.cursor.execute(self.consulta_dvorack)
                self.resultados = self.cursor.fetchall()

                if not self.resultados:
                    print('Nenhum gravadora encontrada.')
                else:
                    print(f"\n{'Nome':<25} | {'Qtde_playlist'}")
                    print("-" * 40)
                    for linha in self.resultados:
                        print(f"{linha.nome_gravadora:<25} | {linha.qtde_playlists:}")
                        print()

            except Exception as e:
                print(f"Erro na consulta: {e}")

        elif self.opcao == '3':
            self.consulta_maior_compositor = """
                select p.nome as 'nome_Playlist', c.nome as 'nome_Compositor', count(*) as 'qtde_de_faixas'
                from Compositor c inner join Faixa_Comp fc inner join Playlists p inner join Faixa_Play fp inner join faixa f 
                on fp.cod_faixa_faixa_play=f.cod_faixa and fp.num_da_faixa_faixa_play=f.num_da_faixa
                on p.cod_pl=fp.cod_pl_faixa_play
                on fc.cod_faixa_faixa_comp=f.cod_faixa and fc.num_da_faixa_faixa_comp=f.num_da_faixa
                on c.cod_compositor=fc.cod_compositor_faixa_comp
                group by p.cod_pl, p.nome, c.nome
                having count(*) >= all
                (select count(*) as 'qtde_de_faixas'
                from Compositor c2 inner join Faixa_Comp fc2 inner join Playlists p2 inner join Faixa_Play fp2 inner join faixa f2 
                on fp2.cod_faixa_faixa_play=f2.cod_faixa and fp2.num_da_faixa_faixa_play=f2.num_da_faixa
                on p2.cod_pl=fp2.cod_pl_faixa_play
                on fc2.cod_faixa_faixa_comp=f2.cod_faixa and fc2.num_da_faixa_faixa_comp=f2.num_da_faixa
                on c2.cod_compositor=fc2.cod_compositor_faixa_comp
                where p2.cod_pl = p.cod_pl
                group by p2.nome, c2.nome)
                """

            try:
                self.cursor.execute(self.consulta_maior_compositor)
                self.resultados = self.cursor.fetchall()

                if not self.resultados:
                    print('Nenhum compositor encontrado.')
                else:
                    print(f"\n{'Nome: ':30} | {'Nome do Compositor': <20} | {'Qtde_de_faixas'}")
                    print("-" * 80)
                    for linha in self.resultados:
                        print(f"{linha.nome_Playlist:<30} | {linha.nome_Compositor: <20} | {linha.qtde_de_faixas}")
                        print()

            except Exception as e:
                print(f"Erro na consulta: {e}")
        
        elif self.opcao == '4':
            self.consulta_barr_concer = """
            select p.nome as 'nome_Playlist', count(*) as 'qtde_de_faixas'
            from Playlists p inner join Faixa_Play fp inner join Faixa f inner join Composicao c
            on f.cod_comp_faixa=c.cod_comp
            on fp.cod_faixa_faixa_play=f.cod_faixa and fp.num_da_faixa_faixa_play=f.num_da_faixa
            on p.cod_pl=fp.cod_pl_faixa_play
            where c.tipo='concerto' and c.descricao='barroco'
            group by p.cod_pl, p.nome
            having count(*) = 
            (select count(*) as 'qtde_de_faixas'
            from Playlists p2 inner join Faixa_Play fp2 inner join Faixa f2 inner join Composicao c2
            on f2.cod_comp_faixa=c2.cod_comp
            on fp2.cod_faixa_faixa_play=f2.cod_faixa and fp2.num_da_faixa_faixa_play=f2.num_da_faixa
            on p2.cod_pl=fp2.cod_pl_faixa_play
            where p2.cod_pl=p.cod_pl
            group by p2.nome)
            """

            try:
                self.cursor.execute(self.consulta_barr_concer)
                self.resultados = self.cursor.fetchall()

                if not self.resultados:
                    print('Nenhum do estilo barroco ou do concerto.')
                else:
                    print(f"\n{'Nome: ':<30} | {'Qtde_de_faixas'}")
                    print("-" * 40)
                    for linha in self.resultados:
                        print(f"{linha.nome_Playlist:<30} | {linha.qtde_de_faixas: <15}")
                        print()

            except Exception as e:
                print(f"Erro na consulta: {e}")

    def fechar_conexao(self):
        if hasattr(self, 'connection'):
            self.connection.close()
            print("Conexão encerrada.")

