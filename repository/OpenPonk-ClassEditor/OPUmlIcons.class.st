"
I am an icon provider for the UML Class Diagram editor. I supply specific icons for UML elements such as classes, attributes, operations, generalizations, associations, and stereotypes.
"
Class {
	#name : 'OPUmlIcons',
	#superclass : 'OPIcons',
	#category : 'OpenPonk-ClassEditor-Plugin',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Plugin'
}

{ #category : 'accessing - icons' }
OPUmlIcons class >> attributeIcon [

	^ self iconAt: #attributeIcon fromContents: self attributeIconContents contents2x: self attributeIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> attributeIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACZklEQVR4nO2XQW7aQBSG3wxd
RqpRzbqwrhQcqQcgJyhZVomb9ASkJ+gRSk9QWifqEnqCpPtKMey6guwqxZWplGWZ6T8WRcgw
9htHSjb5pKf3gz3Dz/jNPBD0wDwauJOBYJh6SBQf1OdIlahsIIhuOorEENKTRAdx6I+gnals
oB0lF5qoQwCTXI5Dfx/SGYFwJviaNtXfxRRyhXxSa8Wv6zNypJKB3SjpI/UQ63ychP4pshOV
DLS/JFMtqElrCE2z8Ru/BemEQDgRRElXEQ0hN5AVitHZAJZ/QETHCDP4Gok00XMkw2c8hhNy
QCDYmH2vbhcpZIYU4p3SysM07/EyQ+7U6i7ngpuBs9+nSusPkBmm8pFofUcYU/HRsz4kC4Fg
045urjSJANKM/DY58rtQtHuWjPAcXkHibR2Pw8YeJAu2geA8DZRaXEFmSElv40N/QCA4T06U
ok+QGVLW9uLDegxZCtsAiq+P1EOYQX9w8nmQK3AyzjXRU0gD+0zAXDxgIEXyEIaND8D1AREd
IwxzXK8jl8IywFniokdUBMsAlnfVeMAtBv1A3gD3vETaQZiJWQ1KIArZ1ni4mG1a1qDKDeT2
vgucM6HUQK7x/MJC/0S2IoR8obX2IVkNSiCsLH/1XEBmSEazyTcrSXo/DhuXZKHQwPrWwo3X
KKomMUDRzjSzQWHe7SwbzxTSQxg29r4NGO8j9RCGORpUy9ag7Abye59R0f/J75yiM8FqAN9i
QMvlR+F9n4SNDjmAxhWjcbUhDdbVsxowBYgJRpC4SXeLCmkb3PFWAwZTB0iV/3hwxhcauA8e
DfwDci8GMCNGDCIAAAAASUVORK5CYII='
]

{ #category : 'private - contents' }
OPUmlIcons class >> attributeIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABOElEQVR4nLWSMUvDQBTH/3d1
FGwkHdx0lyTOLvoJbEexUXEWqp/EOjgKSiqO1k+gi7NpcNdVepC6Odic/xQNOXM6WPqD4713
9/IL3DuBKZmtwI/UHQMGobvJYEVwWQmu0iDLxo9MIedqK/G28wILvwq8SHUZOlw5p0noHjFW
+EuQ8vCNKTSwQIHDtAJ7qgSRambAjRTimCUyrU8k0IpDt8/SwCrweqrP327J+ZqDd9Szj/Ez
O2+TttvksUFFEFynyz8/KAvjljPiVkFF4PfUudY44METS8WV4/IeVqXAWdx2D1kXsM/Ej4av
3F7U0A8sCwTEOrRWg93GEssCQ1CafWVsnEqXoSNlbS3ecWLmEwwBmy4A7NkeTkl+Sfk+vjAF
k8vS9SRsbMCCFw3vIcTo+3JzDMF/mFrwCelFcxGKyNX9AAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> classIcon [

	^ self iconAt: #classIcon fromContents: self classIconContents contents2x: self classIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> classIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAA/klEQVR4nO3XzQ0BYRgE4Hc5
ciBRB1uCFhQglEAllEDEWQlaEHVIOLj6+WYSbGLiNLsu+yQmNnOY97ibxZ/VB7wPyLfn/HG/
LR4RwyhRlsUqazXnh1H3kh4/Bww2p33Z4wXr47g3jeR9QH9zSvvVSQdwmwHFA16lm9pggCrd
1AYDVOmmNhigSje1wQBVuqkNBhTLKtQH/DzgVbqpDQao0k1tMECVbmqDAap0UxsMUKWb2mCA
Kt3UBgNU6aY2GKBKN7XBAFW6qQ0GqNJNbTBAlW5qgwGqdFMbDCiWVVAHrCJikn5V+H4tz3fn
zv16W6a/ZR+xbrSbs68Pk3+pD3gC7Da6IVRr/EkAAAAASUVORK5CYII='
]

{ #category : 'private - contents' }
OPUmlIcons class >> classIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAoElEQVR4nO2TsQ3CMBBF7yx6
iBR6JkgyQjaAHnkWwipY9LBBRghZgAGwROiRj69IIJHqIqfMa+41fraLY4qkDxTnZxFC2ELV
GGOuzT5p+kB+8ndh2tA4utamCUMoc16I5NjadUUKMveo8PgDAjxdAFILcU0KmKTEjeVfAGM0
g0DkF+ZAZCB3vkNhCVWDg6+bTVeY32V676BqjFlcfssUwwfkVHkRNIhwWwAAAABJRU5ErkJg
gg=='
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> constraintIcon [

	^ self iconAt: #constraintIcon fromContents: self constraintIconContents contents2x: self constraintIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> constraintIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACVklEQVR4nO2WQW7aQBSG3zMs
I+GoZt30AsE3aHOCmmVVrCY3ICdoeoKSE5TWqbrEPUGcE9RwAegaV2SRJfj1HxcjV8IzDkZh
k096zO/RjPk9M29mmA7Ms4FaBtzRwkZBcff4HsVOPMqA+sP0If3AlJ4LsYuqDSw0E0tCq9G8
jt8dz6gilQ24wfyNCH8RphMywTKY9NqXUEYYYcT9vnDTdHULaSMqgRdHfNTomqYH7fT8G/bV
FNJGrJE7/EQWgjLYTok8RghRCxU51xPf6aMsBX30uDd/+qnIZ8icr3jpOW3B/bE4keUyxPro
4DEDJrux74SQWzEa6HxLppt5Z/o56TkeVClqxORhNSuMhHYUGFGKGyQehnYEmWGRnMV+OyID
qh8MDAkwiafrozVwepOEJPQWEg1lPPbbLmQl1EigMO4RegPBPEKT15QhnyZ++4r2jNZAcf4t
5su492IAuVcYUcppkAiKjKrz/1hKDag5RP4vIDOe3gByOl1mG1DGkxtQHHQKFP8ZsOgifu8M
ac9oDXSC5B4OWpDgAGlY3AfQMBr7zhlkJdQiRlF7I7pCk4+0xmo2XlW5bKitON/CTWtHa2B9
D/gFmcFMw3HPuYAsRX050ncKaSMUux9Gik4wj4vHq86ESl0cxyO0d/GYUfs4VlexlPgWcgM6
RfiTqNGwIgIiK1sElxEEHm1EjvbrFXiXmS2XkgrInXXU9GotwiJqQTJxX4haeDRh/PKcygYU
ao6xPffRyYORl6jagLrfQhQiUwZVMiUH/XZHrXgUxlzXUcvAPng28BfYmAcw+ZciygAAAABJ
RU5ErkJggg=='
]

{ #category : 'private - contents' }
OPUmlIcons class >> constraintIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABIklEQVR4nLWSQU7CQBiF3/zD
kkSawAG8gB1PYL2BLA1poiewNxBPgJ5AtLLGG9AbOPECsqcGTFjC/P6DkjALTIXwJU3aN39f
ZuY9hT05jIEZTA27ZY+BBMBMhgp5nmzafJXvANFDTD5JHNRQFhQrFBAUIxGzIyJc206zjw1k
LiR+Lj9EjRTpxHYiKxLMcNrg+aJgqJhIn651T2Dgt+7c8g3gu/e01cUG3sTNFxnVa/e2Hc1E
WhEavHxmjrlH4HObtgpUIDA4ySddkW6ppo/tZTRGBQ5ksOsRfiMcbb9Ed0N1eth6iZ44L8dg
sNK6vY7L/ywxjiRG82eMHjMor5zDo7yuGgiBfxrZqFQkj8nLCwfOZPlMBr5YGkmMfqUq/5e9
Db4BVw2BEVczaYUAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> dataTypeIcon [

	^ self iconAt: #dataTypeIcon fromContents: self dataTypeIconContents contents2x: self dataTypeIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> dataTypeIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAB30lEQVR4nO2WQU4CQRBFq3vc
aaJEPYAXkPEE4gnUpVEiNxBPoDcAbgAZXXsE8AS2nIA9GDDRnXT7q4FhlMLVzLCQl1BddFX4
f6CnBkUrZm0gNhA+DkNnxzVHVKIMUYqaajO4NeeFEd7ODRSjQTtr8QStbnmvQiA2cBgNoJ8f
MOC1fWCSBmbFtJE0fGCkYtpIGj4wUjFtJA0fGKnId4a19hRpjNbOkA5ezUWhRyB8Gu7YD3uD
dCl6Szf41EsaPjBS8TDqd9ByTIuMtA5OzGXBhA9vVetcDXtL0UrdmqvduqThAyMV/zDAjPRG
cESWdjA/Oo5oG3sL4IPelQ5KbFbS8IGRinMD7rlb3i/x102ftpK44gZ6q1g9YdQvWVJtpKTJ
nZjyfocSSBo+MFLxtwGaUoz6xpEqIh2ht4DVk5sB7N9j/47ArJdZiQEcxiP+fZH+UwOzXiY3
AziELziEIdK4l8ncAN+GmHrXeF+nCS30VmhKhgZkMIgOZiOZyc0AiphuVDWXe01KkLqBycPo
6wxpjNaqh4dRJ3nlSfjZgIV49mP5gaThAyMV00bS8IGRimkjafjASMW0kTR8YJLFPJAMNIno
Gq88iOdHbGAyZMZ8crM20dJbQZX/oiGfG1gVawPfSeOxMHkNiUUAAAAASUVORK5CYII='
]

{ #category : 'private - contents' }
OPUmlIcons class >> dataTypeIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABLklEQVR4nL2SQU7CQBSG//fo
kkSblLX1ArTcQE+ALg2p4knEE+gNNDbGrZxAb2DhAuKaJtSExE2Z55upJBogqZL4bfrPm87X
15khbIkTxPez2BjT1VgbZh5mPT9zgugufxVCiN9RjJPAJw1op7kAcjlOWgPUoJ1OB9r8hQro
h4Cb3jV9INIStKO37MSfxA+zkAR7WnLYuinL/noBcWFErrTkYODYEPoQdHVYQRhCJNOwKtCo
VBO2TRI6G50G+3E6PTCgJ4YcZknr2c4t3yMo6wTLRd/z/wm42fBlvrjRQWeUBGFtwcomMs6z
XnBbXbTFC3OjYy/PZoEeI+ZlrCXA8yb2GPGF7cJ+HcpGwZ8vUpTmhRp2NNZGF77r/uzqU9tz
/1geaawNs/do98MJtuETP4HVEYUOm2AAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> directedAssociationIcon [

	^ self iconAt: #directedAssociationIcon fromContents: self directedAssociationIconContents contents2x: self directedAssociationIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> directedAssociationIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABoUlEQVR4nO2WT07CUBCHZ1qX
aCCBPSeAcgLjCQxrJMAJ4AbACcQTgAHW6AnUE1A4AXswiLqUjr9WCy1/CrREEtMvmb55L5OZ
r5v2MZ2YUOB/CWjdqSbzeQ8psapm9VxMR+rJ0QSs4cb8RYgusDUbv7OiXu6SQF1wtN40Kh/z
vjAlyQELjfhczejZ2Bu2G2FEIKzhn19PQqxhuwaT6Bw5u9omEUhg13AbL4lAAun2uO8azvJI
wtfI3DkwJQb5RAapC98C6c6kKUJF+kVRqGQYkkTLKllIXVF4ZBjUxMaCmVqDm3gJ6QJGHEyq
PWlgKSMszOF6Lt5Ktcc1tKyShdSH+URN67xWDJFbHNjcDfPxClYLvwKCxeYeDYsENgkQQH2L
iAoIC9Qv5i6SQ3AMcr2N4xwsBUwg0cBSXj33JbANL4FthAKhQCgQChxZwP7amfgU0DqTgiGc
JF9IBY8oghSirJ6PPyD1xCWgdSdF5+/TL2g644ia3HQBWQW1S44hgIYzVqhi/p5pD1Dv5kfC
vFgcjkKsU0R93ufNbdYE/ppQ4OQC36J24CE/JQgxAAAAAElFTkSuQmCC'
]

{ #category : 'private - contents' }
OPUmlIcons class >> directedAssociationIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAA6klEQVR4nO3MvW0CQRCG4W/2
rgAjn2OfJRewDViCAlwAAhqAhAIICCiABFKQAJEiUQB0wBZAADEgCAj3dhgQx4/ET3ASEW+y
o9XMQ0jYawDdXRYdo6EIJZMPmvJ16imge2vtXDSRcd9WKe/P5FJG5kMPgePxSJaWDPzKO5U3
ECQTI/J3u/Mxzz1CxTINfeL/iFFj0HeM3Ae6qzIzV0l5aTj74UAjBc5A+Rt20ZiIqib/WSfZ
fZruLNIxYApfY1z0Bo6A7q9DtlFLxtsxQiaEyvd+TDY1w0UnwFnbxoMUqG4KwUDGqw5AkhID
O25xdRHZ5zjjAAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> enumIcon [

	^ self iconAt: #enumIcon fromContents: self enumIconContents contents2x: self enumIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> enumIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABdklEQVR4nO3XT07CUBAG8OnD
nS4kgWtgvQE3MK4JkSPACawnwCO0qa7xBrY3aLiBazGwwGX7nJnE+izTqsnrnxh+CZOSafN9
kKYEB1p2LJAXcB+3rs7SpQYYQ40cB3zntLdIrvs7fPtV4CLcPNcdbgjW08EMUF5gFG4wvzlY
gLN5ELPA59I2KYMHkZa2SRk8iLS0TcrgQaSlyV1tz/U+XeFJY6i2UwoWyWTgQ4GUwYNIS5P7
8DbPtF7i4S/oeD0djqFAyuBBpKVpFL56ePot/AAvfHEUeNa/ge8F9B1+Qg/+SMrgQaSlqVMF
cBlpcCIoUJDFyXQYQQkpgweRliazQBWlepfJpJ/g4QEpgweRlqaOFdAxjggKlDp5KgsnUgYP
Ii1NhQLt3oQdKFDpnz6K6ccoe0990HCFb0vhhfU8im2QMngQaWmblMGDSEvbpAwexFw2QSrg
A8ANvpoQYIEZoLwA3+X79B4P6y4RqLPe/OCPSVuOBT4APCMrME63E7MAAAAASUVORK5CYII='
]

{ #category : 'private - contents' }
OPUmlIcons class >> enumIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAA+UlEQVR4nKWTQW7CMBBF/5ju
WqmNFPY9AUlPUG7QskaW4CSYqxCxhxtwBIcLcAAiYfYo5gckhIQhRrxN/ngmT46tCF7kJMjn
u7yu6z/GaJRSSztM7EmQzaqNF3zjOdxap4kwoFdUHvDTte4aRNArtoabn1AgQUHokxR8aXW6
YOT81jwUcGDFgV9cIRSUupszNn3DlTYBwLqPAOybCIFkbFqccfLRGdtB4pibvmH/sUAguYe3
LDkrTr13Rk8JQFj3EYB9EyG4OUTLQ/xhbPqGK/cF52s8/DNeUBAbfY1t3AiyonI0fDJGwxf3
pU6/+AxvuQ2l3haXn+kVjmNetRF+Ja6GAAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> extensionIcon [

	^ self iconAt: #extensionIcon fromContents: self extensionIconContents contents2x: self extensionIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> extensionIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABtUlEQVR4nO2UzVHCQBiG3w0e
OcAIZ2MDsnagHcjRwQgdiBWIFUgHosHxCB1AByw2IJ6JA8x4xKwv/oZAgISMXHhmPnjzM7tP
km9XYMNsBWIXkI8DEy5SqpBWPFxKrALS7h+5EC1GGNDHysq2sYRYBXJ2v6MhJCMH1qprZQ8Z
FxKbgKy/ll2tbxh/MYS4VGe7VcZAYhGYfHd3/N5hTLG8DI1kYl/l00PmucQikLOdhgZOGGfg
BM2ulckzzoXX18PbeEEsasi1BXL3zrMWMLEAodHrnmf2GWcQrMgc2P0Kh7jCSujrJytbgY/I
AgsaL4ihsZM4VKfpHjxEFmDjtTRwhBBwspmG5LnwSNs5cYEGY2gMIK+sTJPxk0gCqzReEP6G
FKzQ8PX3+Pr3GEPDCV/4GUx8w+PwyMYghbexZJyC+0EJQJE14Y7rvwY/yR3l3RkjCQQxvSzn
Lzs/W4GtQMwCTpV/FywSUUDWnaKrhYlI6DJ/UiwYvh0viCkB+eCUXBe3jGvBQUcimTC96z0I
3vtHHAIccCQMlFUhU8MK8P5pviS0iQgYEArJRHuVJ/9hRuC/2QpsXOADKIKwIYl7oYUAAAAA
SUVORK5CYII='
]

{ #category : 'private - contents' }
OPUmlIcons class >> extensionIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABBklEQVR4nLWRMUsDMRiG3y8e
Lg4itpvCuUvN5Ky7g44O+SUut7j3HygEcdTdQcE/cC39AYV2u0Lp0KWk+fql9Epbeu3B0QdC
3oTwkOQlVKS0QH8O4/T5rIsNSgm0ze486FeB71NT/8MKpQQNO+jJdCGj3za1S5mX7BU0bJYQ
6IWBSA47Br+2TT3BAtkrJrzbO9eRYyeyXMBjFUXX+X/sFNzY7J9BtxKPZeRM5EY/LXP+ILlY
oO3g0QNfEreigKfU1L6LBR9D7b1rSgSROmVmTUQpsx/JVhAkoZFCwSqVazy8INTFbvomcTuM
mAmxio6u8vpylgLp+x07UKBm+HWJa8wFVagsmAFFvGcR6XESKQAAAABJRU5ErkJggg=='
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> generalizationIcon [

	^ self iconAt: #generalizationIcon fromContents: self generalizationIconContents contents2x: self generalizationIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> generalizationIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACGklEQVR4nO2WQW7aQBSG/2dY
UhVUWNe9AJmcoMkJSpZVYqU9QekJQk7Q9ARFMlGXSU8QegIcLtB0jStAzbLM628HiElMFIyV
bPikN/OPZc/8nnljj+CZ2RjI3YDxBzsggVfr4hHkasD4YcMCZ5RwgL3Aq55TPkhuBszZsKx/
Jz0VuCCiuJIXhe1grzJicynCyIW6H56w+sRI8rXvVZusl5KLAXM6NNZOepT3cBzOwn4loEwl
FwNbfnihwA5i9JgFkSMW0QDdS6+6S5mKMNbCnIYfrMU3yqiz3xzMjfPhehIo8JqXOQv4GOxX
20iBz2QnGsheT35RlhlwoLuz7RdtRwu5oIwYOaXCm7SEXMsAE68N4JAR9fSjf1BtUM2pd8Jz
KN5RRqQmZGYDyTdkJ2MpFkzwvnKFBOb70NV/8VK8ZHNhhmbw2Wxs+YOeQgwl0eO+V2shhbo/
aHGYIxCBBpdebZtyTiYDpvOnaVW/UE6RFh5EW5jiiHwODl6dUMZkMsC1H7IqM7IwYi5UWMdk
MsB9P9Lpuq4KBxxzq87Ns706UXJhYhtW7byjCBF5q3rzQRJBV1V/Ui7gFIvtZLIKIzeSCcd1
X5qYSTYGNgZyNpA8lGQ0YDrhoVVxkQltsigz+N3H6mfC5L99HdjpWEoFN+33exfee0seBtjh
WBw0lx1A7sL7F7kxoS4y4EAClArdx7z5jHsGnpqNgWc38B8hWt4he/9GIAAAAABJRU5ErkJg
gg=='
]

{ #category : 'private - contents' }
OPUmlIcons class >> generalizationIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABF0lEQVR4nM2SwU3DMBSG/+dy
RVApvXFIFwCzAd2AHhGKBBt0A8oGbNBKUcWxbAAb1LAAOXBrpIC4Jn48R3UVqiatlEu/i5+e
5c/2bxNasrdAP2ehuekm2GAvgY7TawvMFTA0UfAirTU7BXqenfJvsWBCSIyEjjuXZtj9lqmS
nYLzeDkm0IjAcgp6BfjxI+qNsaJRoGeZtrZY+EVOJkse1FGn7/NoFFzEqeyI/nsUhFghvQTA
p/QGMtYL9Cy9sxYTd28Qf4HpzI8uD6Vwb26Dab2gTJ5HUoJInTCzJiLDbH+kBQV6ci9SK6ii
4+WVC1CBBybqvaHCgQjcN+W8mEi5HUbILrjK83nWApvnUzTgQ5PyH6WgDa0Ff0D+exFpQAX7
AAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> interfaceIcon [

	^ self iconAt: #interfaceIcon fromContents: self interfaceIconContents contents2x: self interfaceIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> interfaceIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABP0lEQVR4nO2UQU7CUBCGZ6iu
ZCFR13IC7BHwCC5NJHIEOYF4AjkCTWNcegQ8QuUE7CWpC3danjOTtD7IUAh5LSzel/RPm7/J
/6VJH8Ke8QKFQPiShmaRPRuALlQIIozxJBgkN60vevwXuIrnk6rHLaJp77wPRCHQiee0Xx8k
INsSjC2Ql67RNiQYrXSNtiHBaKVrtA0JRittwte0bX6yiUFoQwloYIbHwXVy25rBCtqGBKOV
Np34c0ivP8IWNBAHyd3ZiG6X0DYkGK20kS/wm73TS5f0uBYE84HNo27+n9toGxKMVpax/EXM
07R3MYQNaBsSjFaW4QW8gBeoXUAOIn8UH9JRvAvahgSjla7RNiQYrXSNtiHB2GUdaAJjALin
qw4iEugDUQiEb+np4jsb0W3VElGjGTzkf0khsC+8wB+WKiwwuoQSdAAAAABJRU5ErkJggg=='
]

{ #category : 'private - contents' }
OPUmlIcons class >> interfaceIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAyElEQVR4nN2RwQ2CMBSGXxvv
SoJ3JwBGcAO9G2bADawb4AoS77qBIyALOAAk4t20/qmpaWIDNdz4kub9Le2XV8poIFqQnB6J
lHKF6A3n/FJuglIL4mNzV4wW9B9tlYYBQ6CoaBSR2lfpXJAHUVELNL+DgDkFriuZlhGxvxad
AsxzlAzD5oADW1R8r0WnwICNVwJYX5IF1sXYBZjnKBmGjf9P/Dzja434hfPJ2fsZ+/gRxEXT
wjBF9AYHn7c0nKG6W+7DXEkLhvAGVw2qEf0pHzAAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> interfaceRealizationIcon [

	^ self iconAt: #interfaceRealizationIcon fromContents: self interfaceRealizationIconContents contents2x: self interfaceRealizationIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> interfaceRealizationIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACIklEQVR4nO2WQXLaMBSGn2R3
xwKmZl1ygaDcAE5QWHYSN+QETU/Q9ARNT0BS0+kSegK4QQUXCFnjTliwqy31F22pjY2HGE+Y
ZPLNaOabwUi/9CTLjPbMc4BCA4j+XVkvwi6UWMk6k+3KHJpJoQHqnt/XRC2o6Xgwdp02NBM8
VwzC81uKqA9dwYna0nUG0I0UEsAsvVqEN9AyWpQ5L1kHWaUoJEB06cFnNMM7NDNAZinw+26I
r35HKepCTWe32HwCStiMUhO9ghLndCaPnStKAf/Jj/h2V1NB+ANaRkPNdVO61REB4c0aitgQ
aphz2zqSbypTWmOnAFj6oSZq0BL9ceJWLyjCoTe7wBAfCGCgEUrRhMZgaLkQvZ/nSutPUHSi
x2O3KqAJ6t4MpWB1KHHG3suTl5fQFbkCrC89ujm3LC4hCcJQCazOJdSQKEWuAIc9f0CaXkPv
D6PvkxOnBVvyOAOYFw8tAgG9PyVbRl9MuQJswgTD+e9C93MZRY8dNl7iWKbxtAKY46mDcESA
2VYjetw2UWiAPDytAMsS/AqHUGIvrOaDl2DnTWhmoAJ1Ck3AbX4dnZHo+adKsxpFYKRauHgE
NPXiSSMWoP7Fv9GMapQC0zQdv3UOoLGPkE1wbh3J44qEZsLQVuB+n+q/XzHr4MFb3Oc1AlsE
uJ64Toe2AP3+508Jgg6lwG37KlaCZQhdozU4twfbzPwfsQD74DnA3gP8Bjsd5CHcBil5AAAA
AElFTkSuQmCC'
]

{ #category : 'private - contents' }
OPUmlIcons class >> interfaceRealizationIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABKElEQVR4nKWSX06DQBCHZxd8
M7Ek5d0TtNsbtDfQR1OJ3sDewHoDPIGY1XiM9gZsPYHvkLQ+Czv+2JpaGyokfAlhdmf4mP0j
qCOtBeolvzHX/WeEfxB4GhnobI7SeyJ+eI9CxL80CtTrWllbpoJ4xSSGUnojMw0MUo5GwVBn
KRN94s9jdLLEB2erKBwh5cD4OAOdxyi4Fb6nzFXwod7W51yUholjCOcEkK9H6WxsSSwQblC0
a5mRwqsniScmCpfI1bNdexEjrEVKf1btxVHBPq71r3IhTrxJtRTao53AdVOmhydQ0UrwH60E
jR0onV9gd+8QOjD5SL5ncGRPGALu4RIpeeoF5jLYYGIHarcCSzxD6JAk4kpgiyKhH6QUiZn2
EzrACbrQWfANbe5xEbl3gjEAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> literalIcon [

	^ self iconAt: #literalIcon fromContents: self literalIconContents contents2x: self literalIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> literalIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAA10lEQVR4nO2XTQrCMBBGpz8X
KNR9vYD2CHoC61K0d/BOVVxaT6A3MPYE3Vso7mvitOBGMJlKRIR5q49kMnlkNXHgx7AAWSDe
1ZFYBCVYhiQwzqq9AkiwOL+k4RyXrIE99cTbOpbyfsbY4fre0OZLmAWy60SCc8TY4YKainRw
AkuwAAuwAAuwAAuwAAv8nwAeWXueKzBoUQpuYhkY6z4QoIPNjUMs1uh5HUr7UqSh9g7t5pPR
pspBwQxjPxw4FKswwfQWkkBL+zGBpomAiu+XlPGdLPAtWOABDYm0IRBlG78AAAAASUVORK5C
YII='
]

{ #category : 'private - contents' }
OPUmlIcons class >> literalIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAXklEQVR4nGNkoBBQ3wCDJW8L
/v3/X38pVkQQyCUIMAzQW/y6ASgMMgBDDhvAUDRqwKgBIAAzAIiBNAb4cClWeCKQhgMMA6BJ
uR/IxABAxR8vxooIAJlwABSjDFBsAAAwDjkRiUwC6wAAAABJRU5ErkJggg=='
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> operationIcon [

	^ self iconAt: #operationIcon fromContents: self operationIconContents contents2x: self operationIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> operationIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAB70lEQVR4nO2WQW7TQBSG/xln
B1IdkVyjmZygOUK6RMUinAA4AekJ6A0oMl03NyA5QSc9AawTFEeCHfHjHysVblV7poQqXfiT
RvPbmnn6/d54ZhT2TGNgJwPmYmXYwZ60Lbt/4kEGzOUqzn/9/qBEGQEGKMFAU1Fi9bPWqT1u
Z3wVBOeFYdLFIIe6pIzZ6sg05Ngm3SkCCDJgLpajPMcnymC0xht70jmHB68BV+c833ylLH/5
Zw1MAMmoiYpzYEjxmu2GTLeivn3Z/oYavAZ66eJKoAylG7xWkGFVel2ZOHYiwAEfOV7sPOn2
KSthzGq2X39FWaCVem9fvTijrMR8+fEuF/lIWaB11K/7SzwG/taeA9fzpBNTeumly0y2WfCt
Bcat5jBdnrF7y0Zkdp10BwjgMF1MGfoIBXLKeWNU4DFwK9CMgQYI4CHzGgONgcbAUzew542o
vBWT7DrptNl7ofEVu5htt61474eRg8ex5RHbo3TU3nbccVy+NfE4nvM4NpSVeA24LEi+mQpw
wMcCpXDONlEqyvgIkU0sgiHbCFsYeK1akdn5QuK4sxaC8NX+hiADDpdelmIipUzcBwN+Z+pH
VWW6C8eHU1zLf27GTLrh1CPcQmZ8Z/XzaPwo1/L7cOsDGpmvznXsZOB/0Bj4A3TPNDDNzkqo
AAAAAElFTkSuQmCC'
]

{ #category : 'private - contents' }
OPUmlIcons class >> operationIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABCUlEQVR4nN2SzU3DQBCF3zgc
LWGL5J4KyNIBdGDuWNABoQOoAJcAMhJH6AA6YKGBiDNGMSJHvMNbQ37A4YJzyietdv72zWp3
BC1ZvYC5GUdu4o4BHdKNuFikViBnNu3e0v1BQ2A7Ly4AHDLxpkB9gHZCezMQObEHWxlDM5ib
Y67HffdRjRh8lrBj7H5cMlzfSieV9SJPaTdmaAZr55j8ZddB7pZ1MlevQ6d6HkD3bNq7xzfL
BX4Vef7Kra3Afx/RM8iLkkM0ekx7O3Rr6m98rx5U0A/CTjz9Xk9DYNqJZinyNUiqSLhFXJec
gyMs0BDwmLxIFHqqkAFdX8Sp1CwIN7LF7h7m2tFa4BMrU6IRK9L6+wAAAABJRU5ErkJggg=='
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> packageIcon [

	^ self iconAt: #packageIcon fromContents: self packageIconContents contents2x: self packageIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> packageIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABZElEQVR4nO2UwU3DUBBE9zsc
OSRSKIAGiOmAFnxEyEAJdECoAErAcgHQCTYV5B4kcuAaPrsr/HGsQbGtdXLJkzL59mh3RpZl
R3vmUCAUiPPlhSd69ORivmyN87Rwo1FSXE0KvuxMKDDLl29dwysc+aJMT8752JlQ4Cz/4AfQ
n/d0GnZ1IQzVC7Rd1memSRjqs6zPTJMw1GdZn5kmYai+jG/PqRV+ToF2M9FRlBWXkwX98k+B
YYmIkiKdvvJxo8Ca/9gbHvl2lNfTUz5uFKg9Af/A0gI3do5m3lPJMyu+sQV3z6JU74yKUC9Q
mdagDBUBmdagDBUBmdagDBUBmdagDBUBmdagDBUBmdagDBUBmdagDBUBmdagDBUBmdagDBUB
mdagDBUBmdagDBUBmdagDBUBmdagDBWhbu4CVOCZiG74twsyLnBLTCgQv3yOv7/WT3wcukQW
HY/uimSy4vNfgX1xKPADLs3EISLXeVEAAAAASUVORK5CYII='
]

{ #category : 'private - contents' }
OPUmlIcons class >> packageIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAA6UlEQVR4nO2TQWoCMRSG/5d0
UyhUYQa67QWsvUFv0HZd0s5Naq/RlTCUbnuE9gYZ1124V1D3muc/ASU4Coou/SC8PyT5SB5E
cCRR0P2adEMIj4wNDMKfd/kvdhAFnXI8YWlxNBDFsHrNbhm3Ihy1QAH9GLi8h4ROOepxy/vA
ZXHfNuJCLRBB3xjbR0IIi0IVhbX2ARvoJSr/3J4KcxSwHIRAfeXy+0Qg32zYJ6drVOyVqN7w
Lv+crgmQAsBb/bRE0OzBLtLenAWnEtyV4ykN14x7w4OzymUt1tVnmj8x7o0xFz/+pe2j4BiW
TXqEEduth2IAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> profileIcon [

	^ self iconAt: #profileIcon fromContents: self profileIconContents contents2x: self profileIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> profileIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACkElEQVR4nO2UYW4SQRTH3+zW
xCimkNDP0AvA9gTCCYSPpkXxBNoTsJzAegJBbPxYegLwBCxcoPgZEmhsjInsjv83ZSabOhqh
W/jCL9m3M/tm5v3nvdkRtGV2AowArzMpSaL3koSH7v8j5Nno5OAUrbUwAoqdyWDl4EscompQ
y3bRXBkjoNCZIgHrIpuj2oFPa2AVMKplzfe/UehMfExvkGInIGEBD4kQ1BJP3dOgmpmju3kB
S9rIcp3AtgSYMivDxAVoZ9LYYijD2JxJY4uhDGNzarwvszyB4GVmTMA7n3n0hMb6IHkXszT9
oHxwnAnQ/WO8xhZDGcbmZDhYFIUDIWk8fJU99M6n9Siij5h5OTrJVjCECp+nXZL0wnHoTXCc
bRU/Ta+koLzjuEdaFGOLoQxjc/LO5PdwwIth5KUjXB9ienCl4/9+7E6YI2g5kqHPgli0eAYR
y0zZYijD2JzFzvQCHyvofBN7bkkuFugLj0h+RfASxYCIPpZ7LkgGYm+vKhdhH3NzmNsd1rJV
ArYYyjB3nSbVALs6ws7rRPQWE65Fys3rXWlUtm7CsSTaR/cD5rQwZ4A25t+W5m4MvFYXgGfu
pNxDm4DoJrxCM43n/gLwModL1fKRW0YJuihBEc4+0lrGEAPK1cMCJZRgiBJU5K+wJ5dnxxxW
SwxlGJuTd4W0BnDk8KErHLcpI1XbfZyDJs6BTwD197FUA2OuMaaEMQ2MuT07KdfT2bLFUIax
ORnzG2Ix7DpvShPf2TJTOtXIxhiL5VCG+/2GGnWxPKa53gmL+udFxP2flE7kIkoSWwxlGJsz
aWwxlGHizk1gE9Aiotd4NkEbAuoEjAA+OLhIztB8aBFtXGTv9AE2ArbFTsBv2mm+MPPbVK4A
AAAASUVORK5CYII='
]

{ #category : 'private - contents' }
OPUmlIcons class >> profileIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABOElEQVR4nKWTUU7CQBCG/532
XUjwnRNgvUE9gbwa04SbUG4iaXzHE9gbWDkB75KA790Z/62WEEsNhi/Z7GQm++3MpnW4kEaQ
PO8SVb1n2EFiWVYPww16aASTYrvjNuA6xXKdjWbooRUYYIt1dp3jiEnxUYIwn6KHg4BBaXAl
jnDOZiBm7gm/EJGX6nFY8Vwj8NyE6z/sOdqwFZwcoQ+OlrO/OQWuI0iK7ZTxHuLGkKhEQH0K
tQ0PDapstOoViMQrU18653Izy10cJSzDal+FnJrNRaI71Xp6UsAwZWHDeAygDB2BfN/Y1gJN
N11B6EDVv4pzCw23xdEty9Dav4Vc05VEaW8H4cbDG3BexFHFMlD7pM39+QZBgDPoCG6K7Z6G
K4Znw4Of79lowB0/P1OY63zCex2+xEv4Ak/IuRHrEEpkAAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPUmlIcons class >> stereotypeIcon [

	^ self iconAt: #stereotypeIcon fromContents: self stereotypeIconContents contents2x: self stereotypeIcon2xContents
]

{ #category : 'private - contents' }
OPUmlIcons class >> stereotypeIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACm0lEQVR4nO2VXW4aQQzHPbv7
1lQFFZ6bXAAmJyg9QeG5oNATQE5QcgLoDUCkz5ATJD0BCydon0GCqDyyO/3bfISCq6bSAi/5
SesZ2zNjr70fhk7MSwKbBOy3qXVx1HREBTogxlDbvPKvw1J6BvUpgXx3cn/o4Ft0RpVMlcAm
gVx3gvjHAwlIbBHMdgJrZ9JoMUQwmjNptBgiGM2ZNFoMEYzmTBothghGcyaNFkMEozkZ25um
3DzqOePCUTl7Ld+LSHS8StkGgVx33DDOXBnfL4Wf0mHudtyEbs0Z9NX7zmgxRDCak4G9haEG
w+Owkknlu+OBI2Ox825UzhTho9ztpE+OPhpy4bCSvcQ3ZYbD3sD1FWfVMQo4C+YlsOPIfyRg
u+NCTOYeU/KISjE5iy1foJLn+Zd8t5jKVzSOowGmwN14ZMKYqAcF+9yHsJJ9IKDFEMHsOqX0
v6KBM3SOVXee8RvbQdblX8NtoK3kYhc1pCqOfpjXSBat2I2BAUev2HVCb2Faw4JH9PJcngOi
Aso8RJktfHugPSHak8eeBxP4n90igv7UCpwJdQl0LHtGArhm3pl/Ec8XfSx/jwSkz7DvgQQG
SMASue9eEFTjhVQsBV0qhjP/iIHh7wlIC+ZyB++wqG88/+bZLQj8C9x90xEVsfcnKmj/uwUY
TvsQYhBgb2Go4ZrBnkaZURWTx07tNZTnA3umMKdwSe8xCrDvxRDBaE6GW7Hqfwh7ne/WxYu2
MV47LL9tYQn2jhvYUDReUOWq4CzYnfXOgiKXHksE2PdiiGA0Z9JoMUQwmjNptBgiGM2ZNFoM
EYzmTBothghGcyaNFkMEs+08BloCbSK6wnUMOkigSmCTwPJ9j1qYHjqJDv4t9fX3YZPAqXhJ
4DdA28EwoEa+/AAAAABJRU5ErkJggg=='
]

{ #category : 'private - contents' }
OPUmlIcons class >> stereotypeIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABH0lEQVR4nK2TwW2DQBBF/yw+
ItlIzp00YFNCOohzjujBHRh3QA1BOcfpICVgN2DuQTJIHHKAnfxFii8xEpb9L4zmzz6Yj1Zw
o3pA9H6KrLXPLEfLGPOZvwZ5D1i+lUcVhLhO1SGeB8ICi6xUQLeH+CHBCC2y74QfvyFA7g9w
ebAF2C6E733hBzO0XQTjFaDc3oMA409S23RHI7K1qhsDfaENC/k493zv0Tbt+iKAzZD/ZSaK
KRt7DnCw91Nh1gy6hqLibIEhgMAd1gCQnANrUPRT+pFAThysWRf0/wPcCtp0hYgkqpoIdEWb
L5Xdued74eAKF0N0arqnUSE6AEbo/oBlVlYkTFmOFg/W+3g+4/PvMrUrlqNlzGTn8ugBt+gX
7rfFEXNoD3EAAAAASUVORK5CYII='
]
