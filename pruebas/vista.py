"""python -I vista.py <copia> "WP1 WP2 ..." [seg por punto] [oleada]: hero salta de un punto a otro. Con tropas y torres puestas si oleada>0."""
import sys,pathlib,os
g,wps,seg,ola=sys.argv[1],sys.argv[2].split(),int((sys.argv+['3','3'])[3]) if len(sys.argv)>3 else 3,int(sys.argv[4]) if len(sys.argv)>4 else 0
p=pathlib.Path(g)/'_work/Data/Scripts/Content/Story/TowerDefense.d'; t=p.read_bytes().decode('ascii').replace('\r\n','\n')
def r(a,b):
    global t
    assert t.count(a)==1,a; t=t.replace(a,b)
r('func int ZS_TD_Chaman_Loop ()\n{\n','var int TD_Paso;\nfunc void TD_Vista ()\n{\n	TD_Paso = TD_Paso + 1;\n'+''.join(f'	if (TD_Paso == {5+i*seg}) {{ AI_Teleport (hero, "{w}"); }};\n' for i,w in enumerate(wps))+'};\nfunc int ZS_TD_Chaman_Loop ()\n{\n')
r('	TD_TickControl ();\n','	TD_TickControl ();\n	TD_Vista ();\n')
r('	TD_CerrarPaso ();\n','')
ex='	TD_ClaseNueva = %d; TD_ArmaNueva = %d; TD_ArmaduraNueva = %d; TD_TecnicaNueva = %d;\n'
tro=''
if ola:
    tro='	TD_Oleada = %d;\n'%(ola-1)+''.join('	Wld_InsertNpc (TD_Arquero%d, "TD_TORRE_%02d");\n'%(i,i) for i in (3,7,10))+''.join('	Wld_InsertNpc (TD_Ballestero%d, "TD_TORRE_%02d");\n'%(i,i) for i in (6,2))+ex%(5,3,3,3)+'	Wld_InsertNpc (TD_Mago11, "TD_TORRE_11");\n'+ex%(8,3,3,3)+'	Wld_InsertNpc (TD_Mago8, "TD_TORRE_08");\n'+''.join(ex%(c,n,n,n)+f'	Wld_InsertNpc ({i}, "TD_CAMINO_{w:02d}");\n' for i,c,n,w in (('TD_Paladin1',1,3,11),('TD_Mercenario1',2,2,12),('TD_Pirata1',3,2,10),('TD_Templario1',4,3,9)))
r('	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n','	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n	TD_Dificultad = "Normal"; TD_PctVida = 100; TD_PctFuerza = 100; TD_PctOro = 100; TD_Pausa = %d; TD_Faccion = 1; Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");\n'%(8 if ola else 900)+tro)
q=p.with_name('x.tmp'); q.write_bytes(t.replace('\n','\r\n').encode('ascii')); os.replace(q,p); print(len(wps),'vistas; ultima a los',5+len(wps)*seg,'s de partida')
