"
Stores and provides byte arrays for icons used in the Petri Nets plugin. Utilized by ViewModels and the UI layer to visually represent Petri Net elements.
"
Class {
	#name : 'OPPetriNetsIcons',
	#superclass : 'OPIcons',
	#category : 'OpenPonk-PetriNets-ViewModels',
	#package : 'OpenPonk-PetriNets',
	#tag : 'ViewModels'
}

{ #category : 'accessing - icons' }
OPPetriNetsIcons class >> arcIcon [

	^ self iconAt: #arcIcon fromContents: self arcIconContents contents2x: self arcIcon2xContents
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> arcIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABT0lEQVR4nO2V0U0CQRRFZyvQ
T/+4JVgCdoCJRv+ECoQKoASsAArQRCvQErCD2Q6wgvG8yUIQFt2EJ/qxJ5ncyf7cs/Ngpwh/
TCvQCrQCLgKSJimlcVEU0xjjiEeNcRHodDqJyCDxTAwQWZI/4iIgacoJ3LPNILEgLppIuAgY
qsbANoNEDCFcIrEg9+ImYEjqIzFju2KJiJ3EXglXAUNSj5gjckIaJjFCYh5qcBcwJJ0TbxsS
NpJBncQXAUl3FsGHU9YtEmfkiseyLK/JNQUro935/QrbJ/F/BAwhEYjgg43ghpfaHMETI7gi
1xQsd8SPkOJXtiaR2X7zFe4C4m9I+YxtLqf4gxjWlRuuAmKEVXmmKu/GY3yIJI1TSpNQQXlJ
9L4rNwrWwWj3MnonuvFYl9HWdfxC9GODcsNFQNVNSPkDxUMeNcZF4BBagVagFfgEufuUISSY
umsAAAAASUVORK5CYII='
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> arcIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAsklEQVR4nNWRwQnCQBBFZyrQ
Ev7Jk4d04NqBdhAr0BLswFiB2ol2oB1MCXaw/gTCRiPOgoeQB8PPBP6DYVX+ZAQCAAVjYWZH
Zo8cwS7GeFDVs5lt+OsN5bggSa4isqboyWzIEtQAKCk5UXLnumwljQDAXngnx2NKyZySyO8Z
JdYVBPGZfBXkgHTCg2uw7gkeALYsVyzfuK7aco1yfoL0AhcWS/kgR1AwgplVzB6uwGN4wQsd
jk4RUu3UUwAAAABJRU5ErkJggg=='
]

{ #category : 'accessing - icons' }
OPPetriNetsIcons class >> inhibitorArcIcon [

	^ self iconAt: #inhibitorArcIcon fromContents: self inhibitorArcIconContents contents2x: self inhibitorArcIcon2xContents
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> inhibitorArcIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABgUlEQVR4nO2U0XGCQBRFdysQ
O7gdSDowFUgqUDuIlcQOtIOYCtQKgh1gBcEKyHloEBL9MO6MP3tm3tw78Nx3dwW8ezAxQAwQ
A8QAwQMInHMDKqVyaleAu4KngiApQRZVVWVoB+/9CpmSo0Q7BAkgKWXwGptQ1ygJ8kyIHN8Q
KsAnAVKs7faAbNzx+C3YCK3hXk6AJ2zD3QEkvTLkDWsDtkjGkBKtEaeDbOjpodYz4/4cW+Op
BkljE3cbExaXAxZ/YfEVtoMk61lgrWdLz9Cd8FSNWk3/Zb/fN+u1EQ8oa39hjZK+PlrT/EAB
ArC7PrsrsR3UCkDPgZ4EW9MEMEQIh7jbGFfnv2DK4kv3C0kZPe9Y69nSM3QnPHUXaj2E8OdV
E7tH1tX5LZlxf46tuTuAISlnwABbw5AVklPieoYmlF3fMTzFNoQKYItuGNZDL8LwAzIsWqdj
BAlg6HjUS0KM0A4M/0AmxYUHNFiAHwSOL+CpcisGF+4KnnooMUAMEAPEAN8avKwh3GMB6QAA
AABJRU5ErkJggg=='
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> inhibitorArcIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAwklEQVR4nOWOwQ2CQBREZzuw
A34Hws2DiTRgtBOhA+wAK7AFDrZhxA6WCqQDfGxiotEgCTd9yc/s/PyZrNNE/qnAQFLEXL33
LRpwzCBmNkOOXddt0YBzLqek5KkxBSXhHaEDtmJ6P8cnlNShwMwKSSvmDY6XHJ85XmBl/Ijd
jV3OrnwuSPUBjvviU9M0a1RmFrO7vBQMYWYVgQ2BDOslZfgUn1BQjymIkYpQhAYI7wkXgq8F
DwyESKoJt2jAMZP4gYI7kQdUEeebdzoAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPPetriNetsIcons class >> petriNetIcon [

	^ self iconAt: #petriNetIcon fromContents: self petriNetIconContents contents2x: self petriNetIcon2xContents
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> petriNetIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAC90lEQVR4nO2WsVITURSGzzI6
Y0ccG7v8ltoIY2nB8gSEJ2AprYAnYPMEQmVJ8gSEJ0jyAA6h0s5LYelM0jmjk/U7m7CzGwxS
bMTCb+bMfzh37/1/EnbZyB6YfzOApGMkzrIsjqJoYGaDEEIbrZ2IKpDUQPpZlm2gFQgyQrYJ
MkZrYzHAOeYtWje8QgZm1mLWRH3WI8AubW0UASRtYHRJ60ZdjBKbI+mEtQNaX9tkbURbC+UA
CSZntG7yApNgc1QNt89Sx2piWYDKb6lqgF3WerS1UA5QNjnF5JA2R3/jK3Ak9TDaoXWjYGYD
m92OMmB2gXmLtjYWAzSQAYav0QqYXyFxWOVteIOk1MwOCNLA2A1PMU5tBfw2gCPJP4ktAgwx
j21F/A9wK4CkvgvG36bT6Zu1tbWPBHnGLMA2WisRVSDA7AutEeA7/RPan9QjymdPCeF/lLVR
CeCIOwDjY9oKmB9hfkJbK7cCOJI6hNijzcG8i3liK6ASQDyOkXXK+UCIl5h/on9HOROCjNB7
o9mZFpbsKwJIamF4TnsnBNrlsB7tnYi3qizLUivB3jQsvFlFVI6WfPeLcEibQ1ID8duxp8/M
X1T2GeWo9GKzyPzaXdqciMpRKQAXbSMVWOsjvlYOkDI/pvV5D9mnWszOUJ8NkY7NSJhvoT7f
54yOQUTlqHTY9fV1Mb+h2WxmiG8eGP+wbIbfpgn7nqPOV54bgefHW66bYNJgViBpzLXrrA1Z
iw0KI90zwJ/g8B+c8xjtYpJYCam4u8Z4PEWtMFI9AaYYf+acV+iIAJvMCiRdsrbB2pC12KAw
0j0DsLnN5tRApTuH+QSJzeyQ2R7qs8TMLihnh3nHgHmXMxKDwkilAFwwsAVYiw1Ya7M5NZDk
Zu+ZTfgxDtzrzPx7D8zX0VvMr1WYP9LLAfLDaO+EA47YfEKbIyk2M/+4x2iOuD2RHuc10QL2
XiFJICiaUw7QQFIz26CWMaLSUDJbhmbntSjZjGCEWtwbUQ/Kgwf4BTz+wTBYYDhmAAAAAElF
TkSuQmCC'
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> petriNetIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABUElEQVR4nKWSMU7DQBBFv0+Q
cILMEZIDIJITJJwgTkFFgY+wEg1dQk+RI/gGGIkCiQKLCzCRKCjTUplnW7YsIcWW8qTR/HVm
325kRzqTVmBm26Io4iiKXNLG3XN6L5XAzBJakBRLWiFaHg6HC3IvjSCTlHNqQjYEX9xkxjrn
+UkaQUK7o4KkuaQFm00DiKgKM9tx8i0nf7K8R5DSe2kFJVb/lczdgwbSCsxszek33OKb5QOS
nN5LV+CSRgjGiK4RpKx76QqmbH4nvvEKL+mDqARmlrJ5SWzhFjOaS1pzm0dm5pK2zE35zSWV
t8wbQaZ6eC9g6JmhhPhDfiK/kn+pkh2VUCMEi64gc/cgmEwmBe0fiMpTU+ZXLPfuPu4Kyk2Z
gFMDwwvikfxB3pDnkq6ovepP/gVBHBFkZkH1QJfYwcDBzMY8C5KmVE4Fdz9WgnP4AwhEmxFM
fL1gAAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPPetriNetsIcons class >> placeIcon [

	^ self iconAt: #placeIcon fromContents: self placeIconContents contents2x: self placeIcon2xContents
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> placeIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACfUlEQVR4nO2W4XHaQBCFVx04
FfA6MK7AcgUmFQRXkHRgUUHSgXEHpgKOChAV5KggdHD57iAKEhghYY//+JvZ2eeZ3XfPOhmc
2QfzGaBTAElD2j2VGz+GEGSQZZk3M29mzsxm3vuSfhZnBZCUm9ljCCG3MyCQM7MJQZy10BpA
0lMIYWw9IMjUe/+AfJWMOoqkK9o8hDCkV2A6o5WUs22PDKnc6MzHK6pg3pnZV4Js6AecCrDE
bIhMYLSijX3L/Wr7nkzZvaYn2HXe+zvkARl1gBqPHYN4n4V1QFKBxyMygcfUH7mOjKohXjgW
58gEi50P/4ekX3h9RybwusPL2R7HAszD7m1nYcVCfKS9kVTid42Mfs43riKjKsT9MbxEJli4
YaFE9kYtns0ABcOPyDg4Y3CEvBhJL/jeI6PvBN/CdjQDOAZvkQeDl6D6L7bAN7cdzQC/w/+P
1zsGnb0B2nux8S3xvUEmagEGg0GgJRj8wuAGeTHiQ40Af5CJ9XpdnVuJyIcHkOQZHCBjgPe6
ghW+Q2SiGcAxeIuMgxMGC3sD1OEl3B+cMThCXow6/BkOGVwiEwzfMFwie6MWz1qAiOrXUPuT
6YP2vlXxW+CX2x7HAuQszJEJliYsFdYD9fkyikiasvgNmWCx8N5PkGcj6SceP5AJPJ7xGFuD
jDqK9r7FIhiUtAdMYn8Vcee0p7B77BF2F+zldoRTAa5oDqMqRASzF1pJOTNbUZE4k9v2X7IR
vYL5BW1EgA39gIw6iVS/ji5w+DMHj+0ErQEi4sU0s4Igt/RWOHhBK7z3zlrIqLPR9n5HVG5m
VwSKjz4eGK9iQzkze+Hgkn4WnQK8B58B/gJo/XIwI4xt3wAAAABJRU5ErkJggg=='
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> placeIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABNElEQVR4nK2TgVHCQBBF9yoQ
KuB3AFYAdCAVCB1oBYQKtAOwAtMBoQKlg0sFYAXnu0CiISTjjLyZP5vb/fmXSS7O/klrgKQx
ZYQin977HbWBQzUkPYQQ1lz20G+OzrkFQSnXFbUASesQwhzjjmVi7IwiI5QwGzPbeO8XrAsc
KtBp53cMKwyJXUFSDFnimeFJaVkVMBgMDgz2DCbWgaSMkGGe532WVgRImtDcEjAlILMOdOEt
A55ovtDs0zzSakVSD+8B7zPe15sF1B7LOtCFtwiISIo7f9CcUluRtKXc4+tRzaEC/XzGxHu/
otVA0jKEkOCZ4UlpmUMVkjYYHjFkxsExsz2KDFHCbMLsjZvndqYWEBFPQtlgvqNWcOMXZe7P
O5c0AkrEy7LTEY7EnymzK7QG/JVvBzGtERmx3DsAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPPetriNetsIcons class >> resetArcIcon [

	^ self iconAt: #resetArcIcon fromContents: self resetArcIconContents contents2x: self resetArcIcon2xContents
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> resetArcIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABIklEQVR4nO2SwU3DUAyG/SaJ
R4IJaDeACWgnoUe4wQYdIUyAuXFMJ3h8r1SRFZLIKYq4vE+y7MMv+1PykvwzVaAKVIEqsEhA
VZ/MbMs4iQYynkSFaZomp5RaxluOmIwQyXgWC9AKHUfKgaMMiGQ81wqc4cDOzPaMPZGMJ1Fh
hssLHHilbTnS0UMZTy+gICJ31CQ5552MwIGy+Jn6msmY/LyLlt6TqDOq+pFzVlmX8i4ekDjI
BS9gCDSMq8HxE+1+SkBFZCMzIPhI+wWLO9oLVX7BVOaTdsPxlt6TqDATD+yNtrHLA4tkPH8S
YPGepTtxRDKeqwRYeqKVz3mUAZGMZ7EAi98Zy2KTESIZzyIBVT2Y2UZm0EDGs0hgDapAFagC
VeAbN8ScIbh+WVcAAAAASUVORK5CYII='
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> resetArcIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAwklEQVR4nN2QwQ2CQBBFZzuw
A/7Rm5SiHWAHWoGWoJVICdoBBXhYK5ACTNa3EFajYDTeeMlk5m92Hlmc/clYBZJy733FmFDP
WWRIsDWzGbVkqaZblmVX51zMJTExKAghbFjwZrZgqUIQmI2zHXnN2NAIJB1oE6pDCGQtN5bO
5ClzA/lorbjuBCVtQnVk4bPgRJsnwSt6POFCjBefn7AnrxgbHPWGEJhZThWer9BNUuyF//In
5lysGBPqOYv0Cn5hBII7naBcEdi18iIAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPPetriNetsIcons class >> transitionIcon [

	^ self iconAt: #transitionIcon fromContents: self transitionIconContents contents2x: self transitionIcon2xContents
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> transitionIcon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAAv0lEQVR4nO3WMQ6DMBSDYXIS
ctPSm5KTpHjDrfQPViEZ+BawZJk3UpbBngPmO6DWuvXeX8fr35VS3vu+b8vJzwHruvbjcZnW
mn3Tgkx1wHc5RZsWhMop2rQgVE7RpgWhcoo2LQiVU7RpQaicok0LQuUUbVoQKqdo04JQOUWb
FoTKKdq0IFRO0aYFoXKKNi0IlVO0aUGonKJNC0LlFG1aECqnaNOCUDlFmxaEyinatCDn8hXm
P6CO/i2/23PA8AM+L7ewIU6dYnEAAAAASUVORK5CYII='
]

{ #category : 'private - contents' }
OPPetriNetsIcons class >> transitionIconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAcUlEQVR4nO2SwQmAMAxFkwnU
CZpN7GbWzeom7QTWCeLHgyCFWqwn8UHIh8BLDmFq5D2BMWZF61E1pBjjgH4RKDMviJ7KWFUd
IWDkTDCHEBwVEBEHwfQLPi3wVPdINhOISMKgQ7wFizZcerz9KXhKs2AHjnZ/EXztj14AAAAA
SUVORK5CYII='
]
