from playlist import Gerenciador_de_Plalists

def menu():
    app = Gerenciador_de_Plalists()

    while True:
        print('---------Menu Spot Ber----------')
        print('[1] Criação de Playlists')
        print('[2] Adicionar Faixas a Playlist')
        print('[3] Manutenção de playlists')
        print('[4] Consultas')
        print('[5] Sair')

        resposta = input('Qual opção deseja: ')

        if resposta == '1':
            app.criar_playlist()
        elif resposta == '2':
            app.adicionar_faixas()
        elif resposta == '3':
            app.manutencao_playlist()
        elif resposta == '4':
            app.consultas()
        elif resposta == '5':
            app.fechar_conexao()
            return
        else:
            print('OPÇÃO ESCOLHIDA NÃO TEM NO MENU')

menu()
