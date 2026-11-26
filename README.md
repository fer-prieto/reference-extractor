# reference-extractor

Dado un párrafo de la tesis, devuelve los fragmentos de los libros que más se
le parecen semánticamente, ordenados por similitud, en un `index.html` de un
solo archivo.

No decide qué citar: ordena candidatos para que la decisión sea tuya.

## Instalación

El código vive en git; el corpus (los `.md`) no.

```console
$ git clone git@github.com:fer-prieto/reference-extractor.git
$ cd reference-extractor
$ uv sync
```

Después se dejan los textos en su sitio (fuera de git):

```text
data/
├── tesis/tesis-avance.md
├── references/*.md
└── pdf/            (opcional, no se usa)
```

## Uso

```console
$ make            # índice -> similitudes -> index.html
$ make clean      # borra índice, CSV y HTML
```

Cada etapa también se corre sola:

```console
$ .venv/bin/python bin/index data/references/*.md      # una colección por libro
$ .venv/bin/python bin/score -o data/scores.csv        # tesis contra todas
$ .venv/bin/python bin/render -o index.html            # CSV + markdown -> HTML
$ .venv/bin/python bin/split data/references/*.md      # ver cómo quedó el corte
```

## Piezas

| Filtro | Entrada | Salida | Trabajo |
|---|---|---|---|
| `bin/split` | markdown | JSONL | corta con separadores recursivos |
| `bin/index` | markdown | colecciones Chroma | una colección por libro |
| `bin/score` | tesis | CSV | cada trozo contra todos los libros |
| `bin/render` | CSV + markdown | HTML | visor de tres columnas |

`lib/splitter.py` y `lib/citas.py` son lo único que debe coincidir entre
indexar y consultar: el corte y el modelo.

## El visor

- **Izquierda**: índice sacado de los encabezados del markdown, plegable.
- **Centro**: el documento como página de lectura; cada trozo es seleccionable.
  Sin el índice del documento ni la bibliografía: no se comparan con nada.
- **Derecha**: vacío hasta que se elige un trozo; después, los tres fragmentos
  más parecidos de todos los libros, con su porcentaje.

El índice lateral arranca plegado. El resumen y el abstract aparecen sólo como
título: no se seleccionan. Un trozo se pinta en verde cuando su mejor
coincidencia supera el umbral, que se escribe junto a "Similitud con las
referencias" o se fija con `--umbral` al renderizar (68 % por defecto).

```console
$ python3 bin/render --umbral 72 -o index.html
```

Se abre con doble clic: el HTML lleva dentro el CSV y el markdown, sin
servidor ni red.

## Decisiones

- **Una colección por libro**: el CSV dice de qué libro sale cada fragmento y
  se puede reindexar uno solo sin tocar los demás.
- **Corte recursivo**: párrafo, oración, palabra. Un trozo no mezcla dos
  secciones si puede evitarlo.
- **Sin solapamiento por defecto**: el visor muestra el documento sin repetir
  texto; `--overlap` existe si se prefiere lo contrario.
- **Un chunk = un trozo de 1200 caracteres** como máximo.
- **Sin páginas**: el corpus son `.md`; la página del PDF ya no existe aquí.

## Despliegue

`deploy/visor.sh` publica el visor en una máquina con nginx: copia el HTML a
`/var/www/<dominio>`, escribe el vhost con el certificado de certbot y recarga
nginx. Se ejecuta en el servidor y pide sudo una sola vez. El dominio y el
grupo dueño del directorio se fijan en las primeras variables del script.

```console
$ ./deploy/visor.sh                    # toma ~/visor-index.html
$ ./deploy/visor.sh otro/index.html
```

## Licencia

GPL-3.0-only. Ver `LICENSE`.
