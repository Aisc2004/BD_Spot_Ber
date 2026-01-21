CREATE DATABASE BD_Spot_Per 
ON 
PRIMARY 
(NAME = 'primario_BDSP', 
FILENAME = 'C:\trabalho_spotper\primario_BDSP.mdf', 
SIZE = 5120KB, 
FILEGROWTH = 1024KB 
), 
FILEGROUP BDSP_FLG_Segundo 
( 
NAME = 'FLG_Segundo_001_BDSP', 
FILENAME = 'C:\trabalho_spotper\FLG_Segundo_001_BDSP.ndf', 
SIZE = 2048KB, 
MAXSIZE = 5120KB, 
FILEGROWTH = 1024KB 
), 
( 
NAME ='FLG_Segundo_002_BDSP', 
FILENAME = 'C:\trabalho_spotper\FLG_Segundo_002_BDSP.ndf', 
SIZE = 2048KB, 
MAXSIZE = 5120KB, 
FILEGROWTH = 1024KB 
), 
FILEGROUP BDSP_FLG_Terceiro 
( 
NAME = 'FLG_Terceiro_001_BDSP', 
FILENAME = 'C:\trabalho_spotper\FLG_Terceiro_001_BDSP.ndf', 
SIZE = 1024KB, 
MAXSIZE = 2560KB, 
FILEGROWTH = 30% 
) 
LOG ON 
( 
NAME = 'BDSP_log', 
FILENAME = 'C:\trabalho_spotper\BDSP_log.ldf', 
SIZE = 1024KB, 
FILEGROWTH = 10% 
) 
use BD_Spot_Per 
create table Gravadora 
(cod_grav smallint not null, 
nome nvarchar(50) not null, 
ender nvarchar(50) not null, 
ender_hp nvarchar(50) not null, 
CONSTRAINT gravadora_PK 
PRIMARY KEY (cod_grav) 
) on BDSP_FLG_Segundo 
create table Telefones 
(telefone int not null, 
cod_grav_telefones smallint not null, 
CONSTRAINT telefones_PK  
PRIMARY KEY (telefone, cod_grav_telefones), 
CONSTRAINT telefones_FK  
FOREIGN KEY (cod_grav_telefones) REFERENCES Gravadora(cod_grav) 
ON UPDATE NO ACTION  
ON DELETE NO ACTION 
) on BDSP_FLG_Segundo 
create table Album 
(cod_album smallint not null, 
gravadora nvarchar(50) not null, 
meio_fisico nvarchar(50) not null, 
qtde_meio_fisico smallint not null, 
data_grav datetime not null, 
data_comp datetime not null, 
pr_comp decimal(10, 2) not null, 
descricao nvarchar(50) not null, 
cod_grav_album smallint not null, 
CONSTRAINT album_PK  
PRIMARY KEY (cod_album), 
CONSTRAINT album_FK  
FOREIGN KEY (cod_grav_album) REFERENCES Gravadora(cod_grav) 
ON UPDATE NO ACTION  
ON DELETE NO ACTION, 
CONSTRAINT data_gravacao 
CHECK (data_grav > '2000-01-01'), 
CONSTRAINT meio_fisico_permitido 
CHECK (meio_fisico in ('CD', 'Vinil', 'Download')) 
) on BDSP_FLG_Segundo 
create table Composicao 
(cod_comp smallint not null, 
descricao nvarchar(50) not null, 
tipo nvarchar(50) not null, 
CONSTRAINT composicao_PK  
PRIMARY KEY (cod_comp) 
) on BDSP_FLG_Segundo 
create table Faixa 
(cod_faixa smallint not null, 
num_da_faixa smallint not null, 
meio_fis_faixa nvarchar(50) not null, 
tipo_grav nvarchar(50), 
tipo_comp nvarchar(50) not null, 
tempo_exec decimal(10, 2) not null, 
descricao nvarchar(50) not null, 
cod_album_faixa smallint not null, 
cod_comp_faixa smallint not null, 
CONSTRAINT faixa_PK  
PRIMARY KEY (cod_faixa, num_da_faixa, meio_fis_faixa), 
CONSTRAINT faixa_FK_cod_album 
FOREIGN KEY (cod_album_faixa) REFERENCES Album(cod_album) 
ON UPDATE CASCADE  
ON DELETE CASCADE, 
CONSTRAINT faixa_FK_cod_comp 
FOREIGN KEY (cod_comp_faixa) REFERENCES Composicao(cod_comp) 
ON UPDATE NO ACTION  
ON DELETE NO ACTION 
) on BDSP_FLG_Terceiro 
create table Interpretes 
(interpretes_faixa nvarchar(50) not null, 
cod_faixa_interpretes smallint not null, 
num_da_faixa_interpretes smallint not null, 
meio_fis_faixa_interpretes nvarchar(50) not null, 
CONSTRAINT interpretes_PK 
PRIMARY KEY (interpretes_faixa, cod_faixa_interpretes, 
num_da_faixa_interpretes,  meio_fis_faixa_interpretes), 
CONSTRAINT interpretes_FK  
FOREIGN KEY (cod_faixa_interpretes, num_da_faixa_interpretes, 
meio_fis_faixa_interpretes) REFERENCES Faixa(cod_faixa, num_da_faixa, 
meio_fis_faixa) 
ON UPDATE CASCADE  
ON DELETE CASCADE 
) on BDSP_FLG_Terceiro 
create table Compositores 
(compositores_faixa nvarchar(50) not null, 
cod_faixa_compositores smallint not null, 
num_da_faixa_compositores smallint not null, 
meio_fis_faixa_compositores nvarchar(50) not null, 
CONSTRAINT compositores_PK 
PRIMARY KEY (compositores_faixa, cod_faixa_compositores, 
num_da_faixa_compositores, meio_fis_faixa_compositores), 
CONSTRAINT compositores_FK  
FOREIGN KEY (cod_faixa_compositores, num_da_faixa_compositores, 
meio_fis_faixa_compositores) REFERENCES Faixa(cod_faixa, num_da_faixa, 
meio_fis_faixa) 
ON UPDATE CASCADE 
ON DELETE CASCADE 
) on BDSP_FLG_Terceiro 
create table Playlists 
(cod_pl smallint not null, 
nome nvarchar(50) not null, 
data_criacao datetime not null, 
tempo_exec decimal(10, 2) not null, 
CONSTRAINT playlist_PK  
PRIMARY KEY (cod_pl) 
) on BDSP_FLG_Terceiro 
create table Faixa_Play 
(cod_pl_faixa_play smallint not null, 
cod_faixa_faixa_play smallint not null, 
num_da_faixa_faixa_play smallint not null, 
meio_fis_faixa_faixa_play nvarchar(50) not null, 
data_ult_vez_tocada datetime not null, 
num_vezes_tocada int not null, 
CONSTRAINT faixa_play_PK  
PRIMARY KEY (cod_pl_faixa_play, cod_faixa_faixa_play, 
num_da_faixa_faixa_play, meio_fis_faixa_faixa_play), 
CONSTRAINT faixa_play_FK_pk_faixa  
FOREIGN KEY (cod_faixa_faixa_play, num_da_faixa_faixa_play, 
meio_fis_faixa_faixa_play)  
REFERENCES Faixa(cod_faixa, num_da_faixa, meio_fis_faixa) 
ON UPDATE CASCADE  
ON DELETE CASCADE, 
CONSTRAINT faixa_play_FK_cod_pl 
FOREIGN KEY (cod_pl_faixa_play)  
REFERENCES Playlists(cod_pl) 
ON UPDATE CASCADE  
ON DELETE CASCADE 
) on BDSP_FLG_Terceiro 
create table Interprete 
(cod_int smallint not null, 
nome nvarchar(50) not null, 
tipo nvarchar(50) not null, 
CONSTRAINT interprete_PK  
PRIMARY KEY (cod_int) 
) on BDSP_FLG_Segundo 
create table Faixa_int 
(cod_int_faixa_int smallint not null, 
cod_faixa_faixa_int smallint not null, 
num_da_faixa_faixa_int smallint not null, 
meio_fis_faixa_faixa_int nvarchar(50) not null, 
CONSTRAINT faixa_int_PK  
PRIMARY KEY (cod_int_faixa_int, cod_faixa_faixa_int, 
num_da_faixa_faixa_int, meio_fis_faixa_faixa_int), 
CONSTRAINT faixa_int_FK_pk_faixa  
FOREIGN KEY (cod_faixa_faixa_int, num_da_faixa_faixa_int, 
meio_fis_faixa_faixa_int)  
REFERENCES Faixa(cod_faixa, num_da_faixa, meio_fis_faixa) 
ON UPDATE CASCADE 
ON DELETE CASCADE, 
CONSTRAINT faixa_int_FK_cod_int  
FOREIGN KEY (cod_int_faixa_int)  
REFERENCES Interprete(cod_int) 
ON UPDATE CASCADE  
ON DELETE CASCADE 
) on BDSP_FLG_Segundo 
create table Per_Musical 
(cod_per smallint not null, 
int_tempo nvarchar(50) not null, 
descricao nvarchar(50) not null,  
CONSTRAINT per_musical_PK  
PRIMARY KEY (cod_per) 
) on BDSP_FLG_Segundo 
create table Compositor 
(cod_compositor smallint not null, 
nome nvarchar(50) not null, 
data_morte datetime not null, 
data_nasc datetime not null, 
local_nasc nvarchar(50) not null, 
cod_per_compositor smallint not null, 
CONSTRAINT compositor_PK  
PRIMARY KEY (cod_compositor), 
CONSTRAINT compositor_FK  
FOREIGN KEY (cod_per_compositor)  
REFERENCES Per_Musical(cod_per)  
ON UPDATE NO ACTION  
ON DELETE NO ACTION 
) on BDSP_FLG_Segundo 
create table Faixa_Comp 
(cod_compositor_faixa_comp smallint not null, 
cod_faixa_faixa_comp smallint not null, 
num_da_faixa_faixa_comp smallint not null, 
meio_fis_faixa_faixa_comp nvarchar(50) not null, 
CONSTRAINT faixa_comp_PK  
PRIMARY KEY (cod_compositor_faixa_comp, cod_faixa_faixa_comp, 
num_da_faixa_faixa_comp, meio_fis_faixa_faixa_comp), 
CONSTRAINT faixa_comp_FK_pk_faixa  
FOREIGN KEY (cod_faixa_faixa_comp, num_da_faixa_faixa_comp, 
meio_fis_faixa_faixa_comp)  
REFERENCES Faixa(cod_faixa, num_da_faixa, meio_fis_faixa) 
ON UPDATE CASCADE 
ON DELETE CASCADE, 
CONSTRAINT faixa_comp_FK_cod_compositor  
FOREIGN KEY (cod_compositor_faixa_comp)  
REFERENCES Compositor(cod_compositor) 
ON UPDATE CASCADE  
ON DELETE CASCADE 
) on BDSP_FLG_Segundo
go
create trigger Barroco_DDD on Faixa 
for insert, update 
as 
if exists 
(select * from inserted ins inner join Album al on ins.cod_album_faixa=al.cod_album where al.descricao='Barroco' and ins.tipo_grav<>'DDD') 
begin 
raiserror('RESTRIÇÃO!! Álbuns que possuem faixas do período Barroco só podem possuir faixas do tipo DDD', 16, 1) 
rollback transaction 
end 
go
create trigger album_64_faixas on Faixa 
for insert, update 
as 
if exists 
(select * from inserted ins inner join Faixa f  
on ins.cod_album_faixa=f.cod_album_faixa 
group by f.cod_album_faixa 
having count(*) > 64 
) 
begin 
raiserror('RESTRIÇÃO!! Álbuns não podem possuir mais do que 64 
faixas', 16, 1) 
rollback transaction 
end 
go
create trigger album_preco_de_compra on Album 
for insert, update 
as 
if exists 
(select * from inserted ins 
where ins.pr_comp > 3 *  
(select avg(distinct pr_comp)  
from Album al inner join faixa f  
on al.cod_album=f.cod_album_faixa 
where f.tipo_grav = 'DDD') 
)  
begin 
raiserror('RESTRIÇÃO!! Álbuns não podem possuir preço de compra 3 
vezes superior ao preço médio de álbuns com faixas DDD', 16, 1) 
rollback transaction 
end 
go
create view qtde_al_play_virtual (nome_playlist, qtde_album) 
as 
select pl.nome as 'Nome', count(distinct f.cod_album_faixa) as 
'qtde_album' 
from Playlists pl inner join Faixa_Play fp inner join Faixa f  
on fp.cod_faixa_faixa_play=f.cod_faixa and 
fp.num_da_faixa_faixa_play=f.num_da_faixa 
on pl.cod_pl=fp.cod_pl_faixa_play 
group by pl.nome 
go
create view qtde_al_play_materializada (nome_playlist, qtde_album) 
with schemabinding  
as 
select pl.nome, count_big(*) as 'qtde_album' 
from dbo.Playlists pl inner join dbo.Faixa_Play fp inner join dbo.Faixa 
f 
on fp.cod_faixa_faixa_play=f.cod_faixa and 
fp.num_da_faixa_faixa_play=f.num_da_faixa 
on pl.cod_pl=fp.cod_pl_faixa_play 
group by pl.nome 
go
create unique clustered index I_v1 on qtde_al_play_materializada 
(nome_playlist)
go
create function compositor_albuns 
(@nome_compositor varchar(50)) 
returns @tab_albuns table (cod_album smallint, gravadora nvarchar(50), 
meio_fisico nvarchar(50)) 
as 
begin 
insert into @tab_albuns 
select distinct a.cod_album, a.gravadora, a.meio_fisico 
from Album a inner join Faixa f inner join Faixa_Comp fc inner join 
Compositor c  
on fc.cod_compositor_faixa_comp = c.cod_compositor 
on f.cod_faixa = fc.cod_faixa_faixa_comp and f.num_da_faixa = 
fc.num_da_faixa_faixa_comp 
on a.cod_album = f.cod_album_faixa 
where c.nome like '%' + @nome_compositor + '%' 
return 
end