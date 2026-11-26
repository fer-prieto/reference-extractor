# correcciones — trabajo provisional

Esta carpeta existe porque el visor se está corrigiendo **sin servidor**. Nada
de aquí es el estado final; es el punto de comparación para volver atrás o
replicar.

## Qué hay aquí

| Archivo | Qué es |
|---|---|
| `index.html` | la copia **original** del visor, tal como salió del servidor el 2026‑11‑26 |

Ese archivo está en `.gitignore` (junto con `data/` y el `index.html` de la
raíz) porque contiene el texto completo de la tesis. No se sube al repositorio.

La copia de trabajo sigue donde estaba el original: `index.html` en la raíz del
proyecto. Se abre con doble clic, sin servidor.

## Qué se está corrigiendo

1. **Índice y bibliografía fuera del documento.** Ninguno de los dos se compara
   contra un libro —buscar "Bibliografía/ Anexos" en Berger no significa nada—,
   así que `bin/render` los quita del visor. No se quitan del CSV: los ids de
   los trozos no cambian y el ranking sigue indexado igual.
2. **Índice lateral plegable.** El botón `«` de la esquina superior izquierda
   lo colapsa a una franja de 34 px; la preferencia se recuerda en
   `localStorage`. Da más ancho al documento y al panel derecho.
3. **Tres coincidencias en vez de veinte.** El panel derecho muestra sólo los
   tres fragmentos más parecidos (`const TOP = 3`). Con veinte no se leía nada.
4. **Resumen y abstract no se seleccionan.** Se siguen leyendo, pero no se
   comparan contra los libros: un resumen lo resume todo y el ranking pierde
   sentido. Quedan con la clase `static` y fuera del mapa de selección. El
   título "Resumen" viaja con su párrafo: un trozo que sólo trae encabezados se
   pega al siguiente con texto, para que no quede un título suelto.
5. **Botón del índice más grande y contraído por defecto.** 32 px, con área de
   clic clara; el visor abre sin el índice y lo recuerda en `localStorage`.
6. **Trozo en verde si su mejor coincidencia supera un umbral.** El umbral se
   escribe en el campo de la esquina superior derecha (68 por defecto) y se
   repinta al instante; queda guardado en `localStorage`. `--umbral` fija el
   valor inicial al renderizar. Con el corpus actual: 14 de 33 trozos en verde
   a 68 %, 7 a 70 %, 20 a 66 %.
7. **Paleta neutra.** Fondo blanco roto, grises para texto y bordes, selección
   en gris azulado. El verde queda reservado para el umbral y el ámbar
   desaparece.

Las correcciones viven en `bin/render`, no en el HTML a mano: el visor se
regenera con

```console
$ python3 bin/render -o index.html
```

`bin/render` sólo usa la biblioteca estándar; no necesita `.venv`, ni Chroma, ni
GPU.

## Revertir

```console
$ cp correcciones/index.html index.html
```

## Replicar desde cero

El CSV se reconstruyó desde el HTML original (720 filas, 36 trozos) porque el
`data/scores.csv` del servidor ya no era accesible:

```console
$ git checkout 26375c9 -- bin/render          # render anterior
$ python3 bin/render -o index.html            # reproduce el original
```

Con servidor, el flujo completo es `make`: índice → CSV → HTML. Sin servidor,
`bin/render` alcanza mientras no cambien las similitudes.
