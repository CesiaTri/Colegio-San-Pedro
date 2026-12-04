const SUPABASE_URL = 'https://ysodorfyloeodalkkphn.supabase.co';
const SUPABASE_KEY = 'sb_publishable_F_Ro8XGajrgNbBdlRPaTvQ_hZHiOOhO';

const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);
const CACHE_HORARIOS_SAN_PEDRO = 'horariosSanPedro';

const btnAbrirMenu = document.getElementById('btnAbrirMenu');
const btnCerrarMenu = document.getElementById('btnCerrarMenu');
const menuLateral = document.getElementById('menuLateral');
const overlay = document.getElementById('overlay');
const btnCerrarSesion = document.getElementById('btnCerrarSesion');

function abrirMenu() {
    menuLateral.classList.add('abierto');
    overlay.classList.add('activo');
}

function cerrarMenu() {
    menuLateral.classList.remove('abierto');
    overlay.classList.remove('activo');
}

btnAbrirMenu.addEventListener('click', abrirMenu);
btnCerrarMenu.addEventListener('click', cerrarMenu);
overlay.addEventListener('click', cerrarMenu);

function toggleSubMenu(idSubMenu) {
    const submenu = document.getElementById(idSubMenu);
    const boton = submenu.previousElementSibling;
    submenu.classList.toggle('abierto');
    boton.classList.toggle('activo');
}

if (btnCerrarSesion) {
    btnCerrarSesion.addEventListener('click', function () {
        localStorage.removeItem('ci_usuario');
        localStorage.removeItem('rol_usuario');
        localStorage.removeItem('perfil_usuario');
    });
}

function verificarSesionAdmin() {
    const ciGuardado = localStorage.getItem('ci_usuario');
    const rolGuardado = (localStorage.getItem('rol_usuario') || '').trim().toLowerCase();

    if (!ciGuardado) {
        window.location.href = '../index.html';
        return false;
    }

    if (rolGuardado && rolGuardado !== 'administrativo') {
        window.location.href = `../${rolGuardado}/perfil_${rolGuardado}.html`;
        return false;
    }

    return true;
}

const bloquesPorTurno = {
    mañana: [
        { id: 0, periodo: 1, hora: '8:00 a 9:00', tipo: 'clase' },
        { id: 1, periodo: 2, hora: '9:00 a 10:00', tipo: 'clase' },
        { id: 2, periodo: null, hora: '10:00 a 10:15', tipo: 'recreo', texto: 'RECREO' },
        { id: 3, periodo: 3, hora: '10:15 a 11:15', tipo: 'clase' },
        { id: 4, periodo: 4, hora: '11:15 a 12:15', tipo: 'clase' }
    ],
    tarde: [
        { id: 0, periodo: 1, hora: '1:30 a 2:30', tipo: 'clase' },
        { id: 1, periodo: 2, hora: '2:30 a 3:30', tipo: 'clase' },
        { id: 2, periodo: null, hora: '3:30 a 3:45', tipo: 'recreo', texto: 'RECREO' },
        { id: 3, periodo: 3, hora: '3:45 a 4:45', tipo: 'clase' },
        { id: 4, periodo: 4, hora: '4:45 a 5:45', tipo: 'clase' }
    ]
};

const diasSemana = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes'];

const materiasPorDefecto = [
    'Matemáticas',
    'Lenguaje',
    'Física',
    'Química',
    'Biología',
    'Sociales',
    'Inglés',
    'Artes Plásticas',
    'Música',
    'Educación Física',
    'Informática',
    'Religión'
];

let catalogoMaterias = materiasPorDefecto.map((nombre) => ({ id: null, nombre }));
let catalogoDocentes = [];

const estadoCurso = {
    curso: '1',
    paralelo: 'A',
    turno: 'mañana',
    grado: 'Primaria'
};

let horariosGuardados = {};
try {
    horariosGuardados = JSON.parse(localStorage.getItem(CACHE_HORARIOS_SAN_PEDRO) || '{}');
} catch (_) {
    horariosGuardados = {};
}

let horarioActual = {};
let celdaActiva = null;
let materiaSeleccionada = null;
let docenteSeleccionado = null;

function obtenerClaveCurso() {
    return `${estadoCurso.curso}_${estadoCurso.paralelo}_${estadoCurso.turno}_${estadoCurso.grado}`;
}

function actualizarTituloCuadricula() {
    const turnoTexto = estadoCurso.turno === 'mañana' ? 'Mañana' : 'Tarde';
    document.getElementById('tituloCuadricula').textContent =
        `Cuadrícula de Horario (${estadoCurso.curso}° "${estadoCurso.paralelo}" ${estadoCurso.grado} - Turno ${turnoTexto})`;
}

function nombreMateriaValido(nombre) {
    if (typeof nombre !== 'string') return false;
    const limpio = nombre.trim().replace(/\s+/g, ' ');
    return limpio.length >= 2 && limpio.length <= 60 && /^[A-Za-zÁÉÍÓÚÜáéíóúüÑñ0-9\s.'()-]+$/.test(limpio);
}

function obtenerDocenteValido(docObj) {
    if (!docObj || docObj.id === null || docObj.id === undefined) return null;
    return catalogoDocentes.find((d) => String(d.id) === String(docObj.id)) || null;
}

function obtenerMateriaValida(matObj) {
    if (!matObj || !nombreMateriaValido(matObj.nombre)) return null;
    const nombreLimpio = matObj.nombre.trim().replace(/\s+/g, ' ');

    if (matObj.id !== null && matObj.id !== undefined) {
        const porId = catalogoMaterias.find((m) => String(m.id) === String(matObj.id));
        if (porId) return { id: porId.id, nombre: porId.nombre };
    }

    const porNombre = catalogoMaterias.find(
        (m) => m.nombre.toLowerCase() === nombreLimpio.toLowerCase()
    );
    if (porNombre) return { id: porNombre.id, nombre: porNombre.nombre };

    return { id: null, nombre: nombreLimpio };
}

function esEntradaValida(item) {
    if (!item || typeof item !== 'object') return false;
    const periodoNum = Number(item.periodo);
    const diaValido = diasSemana.includes(item.diaNombre);
    const matValida = obtenerMateriaValida({ id: item.materiaId, nombre: item.materiaNombre });
    const docValido = obtenerDocenteValido({ id: item.docenteId, nombre: item.docenteNombre });

    return (
        Number.isInteger(periodoNum) &&
        periodoNum >= 1 &&
        periodoNum <= 4 &&
        diaValido &&
        Boolean(matValida) &&
        Boolean(docValido)
    );
}

function sanearHorarioObjeto(rawObj) {
    if (!rawObj || typeof rawObj !== 'object') return {};
    const bloques = bloquesPorTurno[estadoCurso.turno] || bloquesPorTurno.mañana;
    const limpio = {};

    for (const [clave, valor] of Object.entries(rawObj)) {
        const partes = clave.split('-');
        if (partes.length !== 2) continue;

        const filaId = Number(partes[0]);
        const diaIndex = Number(partes[1]);
        const bloque = bloques.find((b) => b.id === filaId && b.tipo === 'clase');

        if (!bloque || !Number.isInteger(diaIndex) || diaIndex < 0 || diaIndex >= diasSemana.length) {
            continue;
        }

        const matValida = obtenerMateriaValida({ id: valor?.materiaId, nombre: valor?.materiaNombre });
        const docValido = obtenerDocenteValido({ id: valor?.docenteId, nombre: valor?.docenteNombre });
        const cruceTexto = typeof valor?.cruceTexto === 'string' && valor.cruceTexto.trim().length > 0
            ? valor.cruceTexto.trim()
            : null;

        const normalizado = {
            periodo: bloque.periodo,
            diaNombre: diasSemana[diaIndex],
            materiaId: matValida ? matValida.id : null,
            materiaNombre: matValida ? matValida.nombre : '',
            docenteId: docValido ? docValido.id : null,
            docenteNombre: docValido ? docValido.nombre : '',
            cruceTexto
        };

        if (esEntradaValida(normalizado)) {
            limpio[`${filaId}-${diaIndex}`] = normalizado;
        }
    }

    return limpio;
}

const tbodyHorario = document.getElementById('cuerpoTablaHorario');

function renderizarCuadricula() {
    tbodyHorario.innerHTML = '';
    const bloques = bloquesPorTurno[estadoCurso.turno] || bloquesPorTurno.mañana;

    bloques.forEach((bloque) => {
        const tr = document.createElement('tr');

        if (bloque.tipo === 'recreo') {
            tr.className = 'fila-recreo';
            tr.innerHTML = `
                <td class="hora">${bloque.hora}</td>
                <td colspan="5">${bloque.texto}</td>
            `;
        } else {
            const tdHora = document.createElement('td');
            tdHora.className = 'hora';
            tdHora.textContent = bloque.hora;
            tr.appendChild(tdHora);

            diasSemana.forEach((dia, diaIndex) => {
                const td = document.createElement('td');
                td.className = 'celda-clase';
                const claveCelda = `${bloque.id}-${diaIndex}`;

                if (celdaActiva && celdaActiva.filaId === bloque.id && celdaActiva.diaIndex === diaIndex) {
                    td.classList.add('activa');
                }

                const datosCelda = horarioActual[claveCelda];
                if (datosCelda && esEntradaValida(datosCelda)) {
                    if (datosCelda.cruceTexto) {
                        td.classList.add('cruce-horario');
                    }
                    td.innerHTML = `
                        <span class="celda-materia">${datosCelda.materiaNombre}</span>
                        <span class="celda-docente">${datosCelda.docenteNombre}</span>
                        ${datosCelda.cruceTexto ? `<span class="celda-cruce">${datosCelda.cruceTexto}</span>` : ''}
                    `;
                } else {
                    delete horarioActual[claveCelda];
                    td.innerHTML = '';
                }

                td.addEventListener('click', () => {
                    seleccionarCelda(bloque.id, bloque.periodo, diaIndex, bloque.hora, dia);
                });

                tr.appendChild(td);
            });
        }

        tbodyHorario.appendChild(tr);
    });
}

function seleccionarCelda(filaId, periodo, diaIndex, horaTexto, diaNombre) {
    const bloque = (bloquesPorTurno[estadoCurso.turno] || bloquesPorTurno.mañana)
        .find((b) => b.id === filaId && b.tipo === 'clase');
    if (!bloque) return;

    celdaActiva = {
        filaId,
        periodo: bloque.periodo,
        diaIndex,
        horaTexto,
        diaNombre
    };

    const claveCelda = `${filaId}-${diaIndex}`;
    const datosExistentes = horarioActual[claveCelda];

    if (datosExistentes && esEntradaValida(datosExistentes)) {
        materiaSeleccionada = {
            id: datosExistentes.materiaId ?? null,
            nombre: datosExistentes.materiaNombre
        };
        docenteSeleccionado = {
            id: datosExistentes.docenteId ?? null,
            nombre: datosExistentes.docenteNombre
        };
    } else {
        materiaSeleccionada = null;
        docenteSeleccionado = null;
    }

    document.getElementById('infoCeldaSeleccionada').textContent =
        `Bloque seleccionado: ${diaNombre} (${horaTexto} - Periodo ${bloque.periodo})`;

    document.getElementById('placeholderAsignacion').style.display = 'none';
    document.getElementById('formAsignacion').classList.add('visible');
    document.getElementById('alertaCasilla').style.display = 'none';

    renderizarSelectoresFormulario();
    renderizarCuadricula();
}

function renderizarSelectoresFormulario() {
    const contenedorMaterias = document.getElementById('listaMaterias');
    const contenedorDocentes = document.getElementById('listaDocentes');

    contenedorMaterias.innerHTML = '';
    catalogoMaterias.forEach((mat) => {
        const btn = document.createElement('button');
        btn.type = 'button';
        const estaSel = materiaSeleccionada && materiaSeleccionada.nombre === mat.nombre;
        btn.className = 'btn-selector-item' + (estaSel ? ' seleccionado' : '');
        btn.textContent = mat.nombre;
        btn.addEventListener('click', () => {
            materiaSeleccionada = { id: mat.id, nombre: mat.nombre };
            renderizarSelectoresFormulario();
        });
        contenedorMaterias.appendChild(btn);
    });

    contenedorDocentes.innerHTML = '';
    if (catalogoDocentes.length === 0) {
        contenedorDocentes.innerHTML = '<span style="font-size:12px;color:#dc2626;">No hay docentes válidos registrados.</span>';
    } else {
        catalogoDocentes.forEach((doc) => {
            const btn = document.createElement('button');
            btn.type = 'button';
            const estaSel = docenteSeleccionado && String(docenteSeleccionado.id) === String(doc.id);
            btn.className = 'btn-selector-item' + (estaSel ? ' seleccionado' : '');
            btn.textContent = doc.nombre;
            btn.addEventListener('click', () => {
                docenteSeleccionado = { id: doc.id, nombre: doc.nombre };
                renderizarSelectoresFormulario();
            });
            contenedorDocentes.appendChild(btn);
        });
    }
}

async function cargarCatalogosSupabase() {
    try {
        const [{ data: materiasBD }, { data: profesoresBD }] = await Promise.all([
            supabaseClient.from('materia').select('id, nombre').order('nombre'),
            supabaseClient.from('profesor').select('id, ci_persona, especialidad')
        ]);

        if (materiasBD && materiasBD.length > 0) {
            const validas = materiasBD
                .filter((m) => m.id !== null && m.id !== undefined && nombreMateriaValido(m.nombre))
                .map((m) => ({ id: m.id, nombre: m.nombre.trim().replace(/\s+/g, ' ') }));
            if (validas.length > 0) {
                catalogoMaterias = validas;
            }
        }

        if (profesoresBD && profesoresBD.length > 0) {
            const cis = Array.from(new Set(profesoresBD.map((p) => p.ci_persona).filter(Boolean)));
            const mapaPersonas = new Map();

            if (cis.length > 0) {
                const { data: personasBD } = await supabaseClient
                    .from('persona')
                    .select('ci, nombres, apellidos')
                    .in('ci', cis);

                (personasBD || []).forEach((per) => {
                    mapaPersonas.set(per.ci, per);
                });
            }

            catalogoDocentes = profesoresBD
                .filter((p) => p.id !== null && p.id !== undefined)
                .map((p) => {
                    const per = mapaPersonas.get(p.ci_persona);
                    const nombreCompleto = per
                        ? `${per.nombres || ''} ${per.apellidos || ''}`.trim()
                        : '';
                    return {
                        id: p.id,
                        nombre: nombreCompleto ? `Prof. ${nombreCompleto}` : `Prof. CI ${p.ci_persona}`
                    };
                });
        } else {
            catalogoDocentes = [];
        }

        if (celdaActiva) {
            renderizarSelectoresFormulario();
        }
    } catch (err) {
        console.error('Error cargando materias y profesores:', err);
    }
}

async function buscarCursoEnBD() {
    const variantesTurno = Array.from(new Set([
        estadoCurso.turno,
        estadoCurso.turno.toLowerCase(),
        estadoCurso.turno.charAt(0).toUpperCase() + estadoCurso.turno.slice(1).toLowerCase()
    ]));

    const variantesGrado = Array.from(new Set([
        estadoCurso.grado,
        estadoCurso.grado.toLowerCase(),
        estadoCurso.grado.charAt(0).toUpperCase() + estadoCurso.grado.slice(1).toLowerCase()
    ]));

    const { data: cursos, error } = await supabaseClient
        .from('curso')
        .select('id, turno, grado, nivel, paralelo')
        .in('turno', variantesTurno)
        .in('grado', variantesGrado)
        .eq('nivel', String(estadoCurso.curso))
        .eq('paralelo', String(estadoCurso.paralelo).toUpperCase());

    if (error || !cursos || cursos.length === 0) {
        return null;
    }
    return cursos[0];
}

// --- CONSULTAR CRUCE DE DOCENTE EN OTROS CURSOS ---
async function consultarCruceDocente(diaNombre, periodo, idProfesor, idCursoActualParam = undefined) {
    try {
        let idCursoActual = idCursoActualParam;
        if (idCursoActual === undefined) {
            const cursoActualBD = await buscarCursoEnBD();
            idCursoActual = cursoActualBD ? cursoActualBD.id : null;
        }

        let queryAsig = supabaseClient
            .from('asignacion_docente')
            .select('id, id_curso, id_materia')
            .eq('id_profesor', idProfesor);

        if (idCursoActual !== null) {
            queryAsig = queryAsig.neq('id_curso', idCursoActual);
        }

        const { data: asignacionesProf, error: errAsig } = await queryAsig;
        if (errAsig || !asignacionesProf || asignacionesProf.length === 0) {
            return null;
        }

        const idsAsig = asignacionesProf.map((a) => a.id);
        const { data: choques, error: errHor } = await supabaseClient
            .from('horario')
            .select('id, id_curso, dia_semana, periodo')
            .in('id_asignacion_docente', idsAsig)
            .eq('dia_semana', diaNombre)
            .eq('periodo', Number(periodo));

        if (errHor || !choques || choques.length === 0) {
            return null;
        }

        const idOtroCurso = choques[0].id_curso;
        const { data: otroCurso } = await supabaseClient
            .from('curso')
            .select('nivel, paralelo, grado, turno')
            .eq('id', idOtroCurso)
            .maybeSingle();

        const detalleCurso = otroCurso
            ? `${otroCurso.nivel}° "${otroCurso.paralelo}" ${otroCurso.grado} (${otroCurso.turno})`
            : `Curso ID ${idOtroCurso}`;

        return `Choque: ${detalleCurso}`;
    } catch (err) {
        console.error('Error consultando cruce de docente:', err);
        return null;
    }
}

async function cargarHorarioDeCurso() {
    const clave = obtenerClaveCurso();
    horarioActual = sanearHorarioObjeto(horariosGuardados[clave] || {});

    celdaActiva = null;
    document.getElementById('formAsignacion').classList.remove('visible');
    document.getElementById('placeholderAsignacion').style.display = 'block';
    document.getElementById('alertaCasilla').style.display = 'none';
    document.getElementById('alertaCurso').style.display = 'none';

    actualizarTituloCuadricula();
    renderizarCuadricula();

    try {
        const cursoBD = await buscarCursoEnBD();
        if (!cursoBD) return;

        const { data: horariosBD } = await supabaseClient
            .from('horario')
            .select('id, id_curso, id_asignacion_docente, dia_semana, periodo')
            .eq('id_curso', cursoBD.id);

        if (!horariosBD || horariosBD.length === 0) return;

        const asigIds = Array.from(new Set(horariosBD.map((h) => h.id_asignacion_docente).filter(Boolean)));
        if (asigIds.length === 0) return;

        const { data: asignacionesBD } = await supabaseClient
            .from('asignacion_docente')
            .select('id, id_profesor, id_materia')
            .in('id', asigIds);

        const mapaAsig = new Map((asignacionesBD || []).map((a) => [a.id, a]));
        const mapaMat = new Map(catalogoMaterias.filter((m) => m.id).map((m) => [m.id, m.nombre]));
        const mapaDoc = new Map(catalogoDocentes.filter((d) => d.id).map((d) => [d.id, d.nombre]));

        const bloques = bloquesPorTurno[estadoCurso.turno] || bloquesPorTurno.mañana;
        const reconstruido = {};
        const tareasCruce = [];

        horariosBD.forEach((h) => {
            const bloque = bloques.find((b) => b.tipo === 'clase' && b.periodo === Number(h.periodo));
            const diaIdx = diasSemana.findIndex(
                (d) => d.toLowerCase() === String(h.dia_semana || '').trim().toLowerCase()
            );
            if (!bloque || diaIdx === -1) return;

            const asig = mapaAsig.get(h.id_asignacion_docente);
            const matId = asig?.id_materia ?? null;
            const docId = asig?.id_profesor ?? null;
            const matNombre = mapaMat.get(matId);
            const docNombre = mapaDoc.get(docId);

            if (!matNombre || !docNombre || !docId) return;

            const claveCelda = `${bloque.id}-${diaIdx}`;
            reconstruido[claveCelda] = {
                periodo: bloque.periodo,
                diaNombre: diasSemana[diaIndex],
                materiaId: matId,
                materiaNombre: matNombre,
                docenteId: docId,
                docenteNombre: docNombre,
                cruceTexto: null
            };

            tareasCruce.push(
                consultarCruceDocente(diasSemana[diaIndex], bloque.periodo, docId, cursoBD.id)
                    .then((cruce) => {
                        if (reconstruido[claveCelda]) {
                            reconstruido[claveCelda].cruceTexto = cruce;
                        }
                    })
            );
        });

        await Promise.all(tareasCruce);

        if (Object.keys(reconstruido).length > 0) {
            horarioActual = sanearHorarioObjeto(reconstruido);
            renderizarCuadricula();
        }
    } catch (err) {
        console.error('Error cargando horario del curso desde Supabase:', err);
    }
}

const formAsignacion = document.getElementById('formAsignacion');
const alertaCasilla = document.getElementById('alertaCasilla');

function mostrarAlerta(elemento, texto, tipo) {
    elemento.textContent = texto;
    elemento.style.display = 'block';
    elemento.className = tipo === 'error'
        ? 'mensaje-alerta alerta-error'
        : 'mensaje-alerta alerta-exito';
}

// --- BLOQUEO AL ASIGNAR CASILLA SI HAY CHOQUE DE DOCENTE ---
formAsignacion.addEventListener('submit', async function (event) {
    event.preventDefault();

    if (!celdaActiva || !diasSemana.includes(celdaActiva.diaNombre)) {
        mostrarAlerta(alertaCasilla, 'Seleccione primero una casilla válida en la cuadrícula.', 'error');
        return;
    }

    const periodoNum = Number(celdaActiva.periodo);
    if (!Number.isInteger(periodoNum) || periodoNum < 1 || periodoNum > 4) {
        mostrarAlerta(alertaCasilla, 'El periodo horario seleccionado no es válido.', 'error');
        return;
    }

    const matValida = obtenerMateriaValida(materiaSeleccionada);
    if (!matValida) {
        mostrarAlerta(alertaCasilla, 'Seleccione una materia válida antes de guardar.', 'error');
        return;
    }

    const docValido = obtenerDocenteValido(docenteSeleccionado);
    if (!docValido) {
        mostrarAlerta(alertaCasilla, 'Seleccione un docente registrado válido antes de guardar.', 'error');
        return;
    }

    const detalleCruce = await consultarCruceDocente(
        celdaActiva.diaNombre,
        periodoNum,
        docValido.id
    );

    const claveCelda = `${celdaActiva.filaId}-${celdaActiva.diaIndex}`;

    if (detalleCruce) {
        if (horarioActual[claveCelda]) {
            horarioActual[claveCelda].cruceTexto = detalleCruce;
            renderizarCuadricula();
        }
        mostrarAlerta(
            alertaCasilla,
            `¡Choque de horario! ${docValido.nombre} ya está asignado el ${celdaActiva.diaNombre} (Periodo ${periodoNum}) en ${detalleCruce.replace(/^Choque:\s*/, '')}. No se puede asignar en este bloque.`,
            'error'
        );
        return;
    }

    const nuevaEntrada = {
        periodo: periodoNum,
        diaNombre: celdaActiva.diaNombre,
        materiaId: matValida.id,
        materiaNombre: matValida.nombre,
        docenteId: docValido.id,
        docenteNombre: docValido.nombre,
        cruceTexto: null
    };

    if (!esEntradaValida(nuevaEntrada)) {
        mostrarAlerta(alertaCasilla, 'Datos inválidos: revise la materia, el docente y el bloque horario.', 'error');
        return;
    }

    horarioActual[claveCelda] = nuevaEntrada;
    renderizarCuadricula();

    mostrarAlerta(
        alertaCasilla,
        `Borrador actualizado: ${nuevaEntrada.materiaNombre} (${nuevaEntrada.docenteNombre}) el ${celdaActiva.diaNombre} (${celdaActiva.horaTexto}).`,
        'exito'
    );
});

document.querySelectorAll('.grupo-botones').forEach((grupo) => {
    const filtro = grupo.dataset.filtro;
    const botones = grupo.querySelectorAll('.btn-opcion');

    botones.forEach((boton) => {
        boton.addEventListener('click', () => {
            botones.forEach((b) => b.classList.remove('seleccionado'));
            boton.classList.add('seleccionado');
            estadoCurso[filtro] = boton.dataset.valor;
            cargarHorarioDeCurso();
        });
    });
});

const btnGuardarHorarioCurso = document.getElementById('btnGuardarHorarioCurso');
const alertaCurso = document.getElementById('alertaCurso');

async function asegurarIdMateria(materiaObj) {
    const matValida = obtenerMateriaValida(materiaObj);
    if (!matValida) {
        throw new Error('Se detectó una materia inválida.');
    }
    if (matValida.id) return matValida.id;

    const { data: existente } = await supabaseClient
        .from('materia')
        .select('id')
        .ilike('nombre', matValida.nombre)
        .maybeSingle();

    if (existente?.id) return existente.id;

    const { data: insertada, error } = await supabaseClient
        .from('materia')
        .insert({ nombre: matValida.nombre })
        .select('id')
        .single();

    if (error || !insertada) {
        throw new Error(`No se pudo obtener/crear la materia "${matValida.nombre}".`);
    }
    return insertada.id;
}

async function asegurarAsignacionDocente(idProfesor, idMateria, idCurso, gestion) {
    const docValido = obtenerDocenteValido({ id: idProfesor });
    if (!docValido) {
        throw new Error('Se detectó un docente no válido o inexistente.');
    }

    const { data: existente } = await supabaseClient
        .from('asignacion_docente')
        .select('id')
        .eq('id_profesor', docValido.id)
        .eq('id_materia', idMateria)
        .eq('id_curso', idCurso)
        .eq('gestion', gestion)
        .maybeSingle();

    if (existente?.id) return existente.id;

    const { data: insertada, error } = await supabaseClient
        .from('asignacion_docente')
        .insert({
            id_profesor: docValido.id,
            id_materia: idMateria,
            id_curso: idCurso,
            gestion
        })
        .select('id')
        .single();

    if (error || !insertada) {
        throw new Error(error?.message || 'No se pudo crear la asignación docente.');
    }
    return insertada.id;
}

async function revertirCambiosHorario(snapshotFilas, idsInsertados, idCurso) {
    try {
        if (idsInsertados.length > 0) {
            await supabaseClient.from('horario').delete().in('id', idsInsertados);
        }
        for (const filaAnterior of snapshotFilas) {
            await supabaseClient
                .from('horario')
                .update({
                    id_asignacion_docente: filaAnterior.id_asignacion_docente,
                    dia_semana: filaAnterior.dia_semana,
                    periodo: filaAnterior.periodo
                })
                .eq('id', filaAnterior.id)
                .eq('id_curso', idCurso);
        }
    } catch (revErr) {
        console.error('Error al revertir cambios parciales de horario:', revErr);
    }
}

if (verificarSesionAdmin()) {
    btnGuardarHorarioCurso.addEventListener('click', async function () {
        const saneado = sanearHorarioObjeto(horarioActual);
        horarioActual = saneado;
        renderizarCuadricula();

        const entradas = Object.entries(saneado);

        if (entradas.length === 0) {
            mostrarAlerta(
                alertaCurso,
                'No hay asignaciones válidas para guardar. Verifique materia, docente y bloque horario.',
                'error'
            );
            return;
        }

        for (const [, item] of entradas) {
            if (!esEntradaValida(item)) {
                mostrarAlerta(
                    alertaCurso,
                    `Dato inválido en ${item?.diaNombre || 'día'} (Periodo ${item?.periodo || '?'}). Corríjalo antes de guardar.`,
                    'error'
                );
                return;
            }
        }

        btnGuardarHorarioCurso.disabled = true;
        btnGuardarHorarioCurso.textContent = 'Verificando choques...';
        alertaCurso.style.display = 'none';

        let snapshotFilasPrevias = [];
        const idsInsertadosEnEsteIntento = [];
        let idCursoActual = null;

        try {
            const cursoBD = await buscarCursoEnBD();
            if (!cursoBD) {
                mostrarAlerta(
                    alertaCurso,
                    `No existe el curso ${estadoCurso.curso}° "${estadoCurso.paralelo}" de ${estadoCurso.grado} (${estadoCurso.turno}) en la tabla curso.`,
                    'error'
                );
                return;
            }

            idCursoActual = cursoBD.id;

            // Verificar choques de todos los bloques antes de tocar la base de datos
            const mensajesChoque = [];
            for (const [claveCelda, item] of entradas) {
                const choque = await consultarCruceDocente(
                    item.diaNombre,
                    Number(item.periodo),
                    item.docenteId,
                    cursoBD.id
                );
                if (choque) {
                    horarioActual[claveCelda].cruceTexto = choque;
                    mensajesChoque.push(
                        `${item.diaNombre} (Periodo ${item.periodo}): ${item.docenteNombre} — ${choque}`
                    );
                } else {
                    horarioActual[claveCelda].cruceTexto = null;
                }
            }

            renderizarCuadricula();

            if (mensajesChoque.length > 0) {
                mostrarAlerta(
                    alertaCurso,
                    `No se guardó el horario porque existen choques de docente: ${mensajesChoque.join(' | ')}.`,
                    'error'
                );
                return;
            }

            btnGuardarHorarioCurso.textContent = 'Guardando...';
            const gestionActual = new Date().getFullYear();

            const { data: filasPrevias, error: errPrevias } = await supabaseClient
                .from('horario')
                .select('id, id_curso, id_asignacion_docente, dia_semana, periodo')
                .eq('id_curso', cursoBD.id);

            if (errPrevias) {
                throw new Error(`No se pudo consultar el horario previo: ${errPrevias.message}`);
            }
            snapshotFilasPrevias = filasPrevias || [];

            for (const [, item] of entradas) {
                const idMateria = await asegurarIdMateria({
                    id: item.materiaId,
                    nombre: item.materiaNombre
                });
                const idAsignacion = await asegurarAsignacionDocente(
                    item.docenteId,
                    idMateria,
                    cursoBD.id,
                    gestionActual
                );

                const { data: horarioExistente, error: errBusqHor } = await supabaseClient
                    .from('horario')
                    .select('id')
                    .eq('id_curso', cursoBD.id)
                    .eq('dia_semana', item.diaNombre)
                    .eq('periodo', Number(item.periodo))
                    .maybeSingle();

                if (errBusqHor) {
                    throw new Error(errBusqHor.message);
                }

                if (horarioExistente?.id) {
                    const { error: updError } = await supabaseClient
                        .from('horario')
                        .update({ id_asignacion_docente: idAsignacion })
                        .eq('id', horarioExistente.id);

                    if (updError) throw new Error(updError.message);
                } else {
                    const { data: insertadaHor, error: insError } = await supabaseClient
                        .from('horario')
                        .insert({
                            id_curso: cursoBD.id,
                            id_asignacion_docente: idAsignacion,
                            dia_semana: item.diaNombre,
                            periodo: Number(item.periodo)
                        })
                        .select('id')
                        .single();

                    if (insError || !insertadaHor) {
                        throw new Error(insError?.message || 'No se pudo insertar bloque de horario.');
                    }
                    idsInsertadosEnEsteIntento.push(insertadaHor.id);
                }
            }

            const clave = obtenerClaveCurso();
            horariosGuardados[clave] = JSON.parse(JSON.stringify(horarioActual));
            try {
                localStorage.setItem(CACHE_HORARIOS_SAN_PEDRO, JSON.stringify(horariosGuardados));
            } catch (_) {
                // Ignorar errores de caché
            }

            const turnoTexto = estadoCurso.turno === 'mañana' ? 'Mañana' : 'Tarde';
            mostrarAlerta(
                alertaCurso,
                `¡Horario completo del curso ${estadoCurso.curso}° "${estadoCurso.paralelo}" de ${estadoCurso.grado} (Turno ${turnoTexto}) guardado correctamente en Supabase!`,
                'exito'
            );
        } catch (err) {
            console.error('Error guardando horario:', err);
            if (idCursoActual !== null) {
                await revertirCambiosHorario(snapshotFilasPrevias, idsInsertadosEnEsteIntento, idCursoActual);
            }
            mostrarAlerta(
                alertaCurso,
                `Error al guardar el horario: ${err.message}. Se revirtieron los cambios parciales.`,
                'error'
            );
        } finally {
            btnGuardarHorarioCurso.disabled = false;
            btnGuardarHorarioCurso.textContent = 'Guardar Horario del Curso';
        }
    });

    (async () => {
        await cargarCatalogosSupabase();
        await cargarHorarioDeCurso();
    })();
}