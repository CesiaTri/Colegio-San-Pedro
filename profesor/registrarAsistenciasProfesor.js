const SUPABASE_URL = 'https://ysodorfyloeodalkkphn.supabase.co';
const SUPABASE_KEY = 'sb_publishable_F_Ro8XGajrgNbBdlRPaTvQ_hZHiOOhO';

const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

const ESTADOS_ASISTENCIA_VALIDOS = new Set(['Presente', 'Ausente']);

const btnAbrirMenu = document.getElementById('btnAbrirMenu');
const btnCerrarMenu = document.getElementById('btnCerrarMenu');
const menuLateral = document.getElementById('menuLateral');
const overlay = document.getElementById('overlay');
const btnCerrarSesion = document.getElementById('btnCerrarSesion');

function abrirMenu() {
    if (menuLateral) menuLateral.classList.add('abierto');
    if (overlay) overlay.classList.add('activo');
}

function cerrarMenu() {
    if (menuLateral) menuLateral.classList.remove('abierto');
    if (overlay) overlay.classList.remove('activo');
}

if (btnAbrirMenu) btnAbrirMenu.addEventListener('click', abrirMenu);
if (btnCerrarMenu) btnCerrarMenu.addEventListener('click', cerrarMenu);
if (overlay) overlay.addEventListener('click', cerrarMenu);

if (btnCerrarSesion) {
    btnCerrarSesion.addEventListener('click', function () {
        localStorage.removeItem('ci_usuario');
        localStorage.removeItem('rol_usuario');
        localStorage.removeItem('perfil_usuario');
    });
}

function verificarSesionProfesor() {
    const ciGuardado = localStorage.getItem('ci_usuario');
    const rolGuardado = (localStorage.getItem('rol_usuario') || '').trim().toLowerCase();

    if (!ciGuardado) {
        window.location.href = '../index.html';
        return false;
    }

    if (rolGuardado && rolGuardado !== 'profesor') {
        window.location.href = `../${rolGuardado}/perfil_${rolGuardado}.html`;
        return false;
    }

    return true;
}

const urlParams = new URLSearchParams(window.location.search);
const idCursoRaw = (urlParams.get('curso') || '').trim();
const idCursoNumero = /^\d+$/.test(idCursoRaw) ? Number.parseInt(idCursoRaw, 10) : null;
const gestionParam = (urlParams.get('gestion') || '').trim();
const nombreMateriaParam = (urlParams.get('nombreMateria') || 'Matemáticas').trim();
const nombreCursoParam = (urlParams.get('nombreCurso') || '3° A').trim();
const turnoParam = (urlParams.get('turno') || 'Mañana').trim();

const detallesCursoEl = document.querySelector('.datos-curso-detalle');
if (detallesCursoEl) {
    detallesCursoEl.innerHTML = '';
    const items = [
        { etiqueta: 'Materia:', valor: nombreMateriaParam },
        { etiqueta: 'Curso:', valor: nombreCursoParam },
        { etiqueta: 'Turno:', valor: turnoParam }
    ];
    items.forEach(({ etiqueta, valor }) => {
        const span = document.createElement('span');
        const strong = document.createElement('strong');
        strong.textContent = etiqueta + ' ';
        span.appendChild(strong);
        span.appendChild(document.createTextNode(valor));
        detallesCursoEl.appendChild(span);
    });
}

const inputFecha = document.getElementById('input-fecha');
const cuerpoTablaRegistro = document.getElementById('cuerpo-tabla-registro');
const btnGuardar = document.querySelector('.btn-guardar');

let filasEstudiantes = [];

function obtenerFechaHoyStr() {
    const hoy = new Date();
    const anio = hoy.getFullYear();
    const mes = String(hoy.getMonth() + 1).padStart(2, '0');
    const dia = String(hoy.getDate()).padStart(2, '0');
    return `${anio}-${mes}-${dia}`;
}

function obtenerGestionActiva() {
    if (/^\d{4}$/.test(gestionParam)) {
        const anioGestion = Number.parseInt(gestionParam, 10);
        if (anioGestion >= 2000 && anioGestion <= 2100) return anioGestion;
    }
    return new Date().getFullYear();
}

function inicializarSelectorFecha() {
    if (!inputFecha) return;
    const hoyStr = obtenerFechaHoyStr();
    const gestion = obtenerGestionActiva();
    const inicioAnio = `${gestion}-01-01`;

    inputFecha.min = inicioAnio;
    inputFecha.max = hoyStr;

    if (!inputFecha.value || inputFecha.value > hoyStr || inputFecha.value < inicioAnio) {
        inputFecha.value = hoyStr.startsWith(`${gestion}-`) ? hoyStr : inicioAnio;
    }
}

function validarFechaAsistencia(fechaStr) {
    const texto = String(fechaStr || '').trim();
    if (!/^\d{4}-\d{2}-\d{2}$/.test(texto)) {
        return { valido: false, valor: null, error: 'Seleccione una fecha válida en formato AAAA-MM-DD.' };
    }

    const [anio, mes, dia] = texto.split('-').map(Number);
    const fecha = new Date(anio, mes - 1, dia);

    if (
        fecha.getFullYear() !== anio ||
        fecha.getMonth() !== mes - 1 ||
        fecha.getDate() !== dia
    ) {
        return { valido: false, valor: null, error: 'La fecha ingresada no existe en el calendario.' };
    }

    const hoyStr = obtenerFechaHoyStr();
    if (texto > hoyStr) {
        return {
            valido: false,
            valor: null,
            error: `Fecha inválida: no se puede registrar asistencia en una fecha posterior a hoy (${hoyStr}).`
        };
    }

    const gestion = obtenerGestionActiva();
    if (anio !== gestion) {
        return { valido: false, valor: null, error: `La fecha debe pertenecer a la gestión activa (${gestion}).` };
    }

    return { valido: true, valor: texto, error: null };
}

function validarFilasAsistencia(lista) {
    if (!Array.isArray(lista) || lista.length === 0) {
        return { valido: false, error: 'No hay estudiantes matriculados para registrar asistencia.' };
    }

    const matriculasVistas = new Set();

    for (let i = 0; i < lista.length; i++) {
        const est = lista[i];
        const idMat = Number(est?.id_matricula);

        if (!Number.isInteger(idMat) || idMat <= 0) {
            return { valido: false, error: `Matrícula inválida en la fila ${i + 1}.` };
        }

        if (matriculasVistas.has(idMat)) {
            return { valido: false, error: `Estudiante duplicado en la fila ${i + 1}.` };
        }
        matriculasVistas.add(idMat);

        if (!ESTADOS_ASISTENCIA_VALIDOS.has(est?.estado)) {
            return {
                valido: false,
                error: `Estado de asistencia inválido para ${est?.nombre || `fila ${i + 1}`}. Debe ser Presente o Ausente.`
            };
        }
    }

    return { valido: true, error: null };
}

function cambiarEstado(index, estado) {
    if (!filasEstudiantes[index] || !ESTADOS_ASISTENCIA_VALIDOS.has(estado)) return;
    filasEstudiantes[index].estado = estado;

    const btnPresente = document.getElementById(`btn-p-${index}`);
    const btnAusente = document.getElementById(`btn-a-${index}`);

    if (estado === 'Presente') {
        if (btnPresente) btnPresente.className = 'btn-estado activo-presente';
        if (btnAusente) btnAusente.className = 'btn-estado';
    } else {
        if (btnPresente) btnPresente.className = 'btn-estado';
        if (btnAusente) btnAusente.className = 'btn-estado activo-ausente';
    }
}

function renderizarTablaEstudiantes() {
    if (!cuerpoTablaRegistro) return;

    if (filasEstudiantes.length === 0) {
        cuerpoTablaRegistro.innerHTML = `
            <tr>
                <td colspan="2">No hay estudiantes matriculados en este curso.</td>
            </tr>
        `;
        return;
    }

    cuerpoTablaRegistro.innerHTML = '';
    filasEstudiantes.forEach((est, index) => {
        const esPresente = est.estado !== 'Ausente';
        const tr = document.createElement('tr');

        const tdNombre = document.createElement('td');
        tdNombre.className = 'columna-nombre';
        tdNombre.textContent = est.nombre;

        const tdEstado = document.createElement('td');
        tdEstado.className = 'columna-estado';

        const grupoBotones = document.createElement('div');
        grupoBotones.className = 'grupo-botones-estado';

        const btnP = document.createElement('button');
        btnP.type = 'button';
        btnP.id = `btn-p-${index}`;
        btnP.className = `btn-estado ${esPresente ? 'activo-presente' : ''}`;
        btnP.textContent = 'Presente';
        btnP.addEventListener('click', () => cambiarEstado(index, 'Presente'));

        const btnA = document.createElement('button');
        btnA.type = 'button';
        btnA.id = `btn-a-${index}`;
        btnA.className = `btn-estado ${!esPresente ? 'activo-ausente' : ''}`;
        btnA.textContent = 'Ausente';
        btnA.addEventListener('click', () => cambiarEstado(index, 'Ausente'));

        grupoBotones.appendChild(btnP);
        grupoBotones.appendChild(btnA);
        tdEstado.appendChild(grupoBotones);
        tr.appendChild(tdNombre);
        tr.appendChild(tdEstado);
        cuerpoTablaRegistro.appendChild(tr);
    });
}

async function cargarEstudiantesYAsistenciaFecha() {
    if (!cuerpoTablaRegistro) return;

    if (!idCursoNumero || idCursoNumero <= 0) {
        filasEstudiantes = [];
        cuerpoTablaRegistro.innerHTML = `
            <tr>
                <td colspan="2" style="color:#dc2626;font-weight:600;">Curso no válido o no especificado en la URL. Regrese y seleccione una clase.</td>
            </tr>
        `;
        if (btnGuardar) btnGuardar.disabled = true;
        return;
    }

    const validacionFecha = validarFechaAsistencia(inputFecha ? inputFecha.value : '');
    if (!validacionFecha.valido) {
        filasEstudiantes = [];
        cuerpoTablaRegistro.innerHTML = `
            <tr>
                <td colspan="2" style="color:#dc2626;font-weight:600;">${validacionFecha.error}</td>
            </tr>
        `;
        if (btnGuardar) btnGuardar.disabled = true;
        return;
    }

    const fechaSeleccionada = validacionFecha.valor;
    const gestion = obtenerGestionActiva();

    cuerpoTablaRegistro.innerHTML = `
        <tr>
            <td colspan="2">Cargando lista de estudiantes...</td>
        </tr>
    `;

    try {
        const { data, error } = await supabaseClient
            .from('vista_estudiantes_asistencia_fecha')
            .select('id_matricula, id_estudiante, id_curso, gestion, ci_persona, apellidos, nombres, nombre_completo, id_asistencia, fecha, estado_asistencia')
            .eq('gestion', gestion)
            .eq('id_curso', idCursoNumero)
            .order('apellidos', { ascending: true })
            .order('nombres', { ascending: true });

        if (error) {
            console.error('Error consultando vista_estudiantes_asistencia_fecha:', error);
            cuerpoTablaRegistro.innerHTML = `
                <tr>
                    <td colspan="2" style="color:#dc2626;font-weight:600;">Error al cargar los estudiantes.</td>
                </tr>
            `;
            return;
        }

        const registros = Array.isArray(data) ? data : [];
        const mapaPorMatricula = new Map();

        for (const fila of registros) {
            const idMat = Number(fila.id_matricula);
            if (!Number.isInteger(idMat) || idMat <= 0) continue;

            if (!mapaPorMatricula.has(idMat)) {
                mapaPorMatricula.set(idMat, {
                    id_matricula: idMat,
                    id_asistencia: null,
                    nombre: (fila.nombre_completo || `${fila.apellidos || ''}, ${fila.nombres || ''}`.trim() || 'Sin nombre').trim(),
                    estado: 'Presente'
                });
            }

            if (fila.fecha === fechaSeleccionada) {
                const actual = mapaPorMatricula.get(idMat);
                actual.id_asistencia = fila.id_asistencia ? Number(fila.id_asistencia) : null;
                const estLower = String(fila.estado_asistencia || '').trim().toLowerCase();
                actual.estado = estLower === 'ausente' ? 'Ausente' : 'Presente';
            }
        }

        filasEstudiantes = Array.from(mapaPorMatricula.values());
        if (btnGuardar) btnGuardar.disabled = filasEstudiantes.length === 0;
        renderizarTablaEstudiantes();
    } catch (err) {
        console.error('Error inesperado cargando estudiantes para asistencia:', err);
    }
}

async function guardarAsistencia() {
    if (!idCursoNumero || idCursoNumero <= 0) {
        alert('Curso inválido. Regrese a la lista de clases y vuelva a intentarlo.');
        return;
    }

    const validacionFecha = validarFechaAsistencia(inputFecha ? inputFecha.value : '');
    if (!validacionFecha.valido) {
        alert(validacionFecha.error);
        return;
    }

    const validacionFilas = validarFilasAsistencia(filasEstudiantes);
    if (!validacionFilas.valido) {
        alert(validacionFilas.error);
        return;
    }

    const fechaSeleccionada = validacionFecha.valor;

    if (btnGuardar) {
        btnGuardar.disabled = true;
        btnGuardar.textContent = 'Guardando...';
    }

    try {
        for (const est of filasEstudiantes) {
            if (est.id_asistencia) {
                const { error: updErr } = await supabaseClient
                    .from('asistencia')
                    .update({
                        estado: est.estado,
                        fecha: fechaSeleccionada
                    })
                    .eq('id', est.id_asistencia)
                    .eq('id_matricula', est.id_matricula);

                if (updErr) throw updErr;
            } else {
                const { data: existente, error: busqErr } = await supabaseClient
                    .from('asistencia')
                    .select('id')
                    .eq('id_matricula', est.id_matricula)
                    .eq('fecha', fechaSeleccionada)
                    .maybeSingle();

                if (busqErr) throw busqErr;

                if (existente?.id) {
                    const { error: updErr } = await supabaseClient
                        .from('asistencia')
                        .update({ estado: est.estado })
                        .eq('id', existente.id);

                    if (updErr) throw updErr;
                } else {
                    const { error: insErr } = await supabaseClient
                        .from('asistencia')
                        .insert({
                            id_matricula: est.id_matricula,
                            fecha: fechaSeleccionada,
                            estado: est.estado
                        });

                    if (insErr) throw insErr;
                }
            }
        }

        alert('¡Asistencia registrada exitosamente para la fecha seleccionada!');
        window.location.href = 'asistencias_profesor.html';
    } catch (err) {
        console.error('Error guardando asistencia:', err);
        alert('Ocurrió un error al guardar la asistencia.');
        if (btnGuardar) {
            btnGuardar.disabled = false;
            btnGuardar.textContent = 'Guardar Asistencia';
        }
    }
}

if (verificarSesionProfesor()) {
    inicializarSelectorFecha();

    if (btnGuardar) {
        btnGuardar.addEventListener('click', guardarAsistencia);
    }

    if (inputFecha) {
        inputFecha.addEventListener('change', cargarEstudiantesYAsistenciaFecha);
    }

    cargarEstudiantesYAsistenciaFecha();
}