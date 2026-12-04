const SUPABASE_URL = 'https://ysodorfyloeodalkkphn.supabase.co';
const SUPABASE_KEY = 'sb_publishable_F_Ro8XGajrgNbBdlRPaTvQ_hZHiOOhO';

const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

const TRIMESTRES_VALIDOS = new Set([1, 2, 3]);
const PUNTAJE_MINIMO = 0;
const PUNTAJE_MAXIMO = 100;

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

const ciGuardado = localStorage.getItem('ci_usuario');
const urlParams = new URLSearchParams(window.location.search);

const idAsignacionRaw = (urlParams.get('asignacion') || '').trim();
const idAsignacionParam = /^\d+$/.test(idAsignacionRaw) ? Number.parseInt(idAsignacionRaw, 10) : null;

const idCursoRaw = (urlParams.get('curso') || '').trim();
const idCursoNumero = /^\d+$/.test(idCursoRaw) ? Number.parseInt(idCursoRaw, 10) : null;

const gestionRaw = (urlParams.get('gestion') || '').trim();
const gestionNumero = /^\d{4}$/.test(gestionRaw) ? Number.parseInt(gestionRaw, 10) : null;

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

const selectTrimestre = document.getElementById('select-trimestre');
const cuerpoTablaRegistroNotas = document.getElementById('cuerpo-tabla-registro-notas');
const btnGuardar = document.querySelector('.btn-guardar');

let filasNotas = [];

function validarTrimestre(valorRaw) {
    const texto = String(valorRaw ?? '').trim();
    if (!/^[123]$/.test(texto)) {
        return { valido: false, valor: null, error: 'Seleccione un trimestre válido (1er, 2do o 3er).' };
    }
    const num = Number.parseInt(texto, 10);
    if (!TRIMESTRES_VALIDOS.has(num)) {
        return { valido: false, valor: null, error: 'El trimestre seleccionado no es válido.' };
    }
    return { valido: true, valor: num, error: null };
}

function validarPuntaje(valorRaw) {
    const texto = String(valorRaw ?? '').trim().replace(',', '.');
    if (texto === '') {
        return { valido: true, vacio: true, valor: null, error: null };
    }

    if (!/^\d{1,3}(?:\.\d{1,2})?$/.test(texto)) {
        return {
            valido: false,
            vacio: false,
            valor: null,
            error: `Ingrese un puntaje válido entre ${PUNTAJE_MINIMO} y ${PUNTAJE_MAXIMO} (máximo 2 decimales).`
        };
    }

    const numero = Number.parseFloat(texto);
    if (!Number.isFinite(numero) || numero < PUNTAJE_MINIMO || numero > PUNTAJE_MAXIMO) {
        return {
            valido: false,
            vacio: false,
            valor: null,
            error: `El puntaje debe estar entre ${PUNTAJE_MINIMO} y ${PUNTAJE_MAXIMO}.`
        };
    }

    return { valido: true, vacio: false, valor: Number(numero.toFixed(2)), error: null };
}

async function resolverAsignacionDocenteSiFalta() {
    if (idAsignacionParam && idAsignacionParam > 0) {
        return idAsignacionParam;
    }

    if (!idCursoNumero || idCursoNumero <= 0) return null;

    let query = supabaseClient
        .from('vista_clases_notas_profesor')
        .select('id_asignacion_docente')
        .eq('id_curso', idCursoNumero);

    if (ciGuardado && /^\d+$/.test(ciGuardado.trim())) {
        query = query.eq('ci_persona', Number.parseInt(ciGuardado.trim(), 10));
    }

    if (gestionNumero) {
        query = query.eq('gestion', gestionNumero);
    }

    const { data, error } = await query.limit(1).maybeSingle();
    if (error || !data) return null;

    const idRes = Number(data.id_asignacion_docente);
    return Number.isInteger(idRes) && idRes > 0 ? idRes : null;
}

function sincronizarPuntajeFila(index, rawVal) {
    if (!filasNotas[index]) return;
    const res = validarPuntaje(rawVal);
    filasNotas[index].puntaje = res.valido && !res.vacio ? res.valor : null;
}

function renderizarTablaNotas() {
    if (!cuerpoTablaRegistroNotas) return;

    if (filasNotas.length === 0) {
        cuerpoTablaRegistroNotas.innerHTML = `
            <tr>
                <td colspan="2">No hay estudiantes matriculados en este curso.</td>
            </tr>
        `;
        return;
    }

    cuerpoTablaRegistroNotas.innerHTML = '';
    filasNotas.forEach((est, index) => {
        const valorInput = est.puntaje !== null && est.puntaje !== undefined ? String(est.puntaje) : '';
        const tr = document.createElement('tr');

        const tdNombre = document.createElement('td');
        tdNombre.className = 'columna-nombre';
        tdNombre.textContent = est.nombre;

        const tdPuntaje = document.createElement('td');
        tdPuntaje.className = 'columna-puntaje';

        const inputEl = document.createElement('input');
        inputEl.type = 'number';
        inputEl.min = String(PUNTAJE_MINIMO);
        inputEl.max = String(PUNTAJE_MAXIMO);
        inputEl.step = '0.01';
        inputEl.className = 'input-puntaje';
        inputEl.value = valorInput;
        inputEl.id = `nota-${index}`;
        inputEl.placeholder = `${PUNTAJE_MINIMO} - ${PUNTAJE_MAXIMO}`;

        inputEl.addEventListener('input', (e) => sincronizarPuntajeFila(index, e.target.value));
        inputEl.addEventListener('change', (e) => sincronizarPuntajeFila(index, e.target.value));

        tdPuntaje.appendChild(inputEl);
        tr.appendChild(tdNombre);
        tr.appendChild(tdPuntaje);
        cuerpoTablaRegistroNotas.appendChild(tr);
    });
}

async function cargarEstudiantesYNotasTrimestre() {
    if (!cuerpoTablaRegistroNotas) return;

    if (!idCursoNumero || idCursoNumero <= 0) {
        filasNotas = [];
        cuerpoTablaRegistroNotas.innerHTML = `
            <tr>
                <td colspan="2" style="color:#dc2626;font-weight:600;">Curso no válido o no especificado en la URL. Regrese y seleccione una clase.</td>
            </tr>
        `;
        if (btnGuardar) btnGuardar.disabled = true;
        return;
    }

    const validacionTrim = validarTrimestre(selectTrimestre ? selectTrimestre.value : '1');
    if (!validacionTrim.valido) {
        filasNotas = [];
        cuerpoTablaRegistroNotas.innerHTML = `
            <tr>
                <td colspan="2" style="color:#dc2626;font-weight:600;">${validacionTrim.error}</td>
            </tr>
        `;
        if (btnGuardar) btnGuardar.disabled = true;
        return;
    }

    const trimestreSeleccionado = validacionTrim.valor;
    const idAsignacionResuelto = await resolverAsignacionDocenteSiFalta();

    cuerpoTablaRegistroNotas.innerHTML = `
        <tr>
            <td colspan="2">Cargando estudiantes y notas...</td>
        </tr>
    `;

    try {
        let query = supabaseClient
            .from('vista_estudiantes_notas_trimestre')
            .select('id_matricula, id_estudiante, id_curso, gestion, ci_persona, apellidos, nombres, nombre_completo, id_nota, id_asignacion_docente, trimestre, puntaje')
            .eq('id_curso', idCursoNumero);

        if (gestionNumero) {
            query = query.eq('gestion', gestionNumero);
        }

        const { data, error } = await query
            .order('apellidos', { ascending: true })
            .order('nombres', { ascending: true });

        if (error) {
            console.error('Error consultando vista_estudiantes_notas_trimestre:', error);
            cuerpoTablaRegistroNotas.innerHTML = `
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
                    id_nota: null,
                    nombre: (fila.nombre_completo || `${fila.apellidos || ''}, ${fila.nombres || ''}`.trim() || 'Sin nombre').trim(),
                    puntaje: null
                });
            }

            const coincideTrimestre = Number(fila.trimestre) === trimestreSeleccionado;
            const coincideAsignacion =
                !idAsignacionResuelto ||
                Number(fila.id_asignacion_docente) === Number(idAsignacionResuelto);

            if (coincideTrimestre && coincideAsignacion && fila.puntaje !== null && fila.puntaje !== undefined) {
                const actual = mapaPorMatricula.get(idMat);
                actual.id_nota = fila.id_nota ? Number(fila.id_nota) : null;
                actual.puntaje = Number(fila.puntaje);
            }
        }

        filasNotas = Array.from(mapaPorMatricula.values());
        if (btnGuardar) btnGuardar.disabled = filasNotas.length === 0;
        renderizarTablaNotas();
    } catch (err) {
        console.error('Error inesperado cargando notas para registro:', err);
    }
}

async function actualizarOInsertarNota(est, trimestreSeleccionado, idAsignacionResuelto) {
    if (est.id_nota) {
        const { data: updatedById, error: updIdErr } = await supabaseClient
            .from('nota')
            .update({
                puntaje: est.puntaje,
                trimestre: trimestreSeleccionado,
                id_asignacion_docente: idAsignacionResuelto
            })
            .eq('id', est.id_nota)
            .select('id');

        if (updIdErr) throw updIdErr;
        if (Array.isArray(updatedById) && updatedById.length > 0) {
            return;
        }
    }

    const { data: existentes, error: busqErr } = await supabaseClient
        .from('nota')
        .select('id')
        .eq('id_matricula', est.id_matricula)
        .eq('id_asignacion_docente', idAsignacionResuelto)
        .eq('trimestre', trimestreSeleccionado)
        .order('id', { ascending: true });

    if (busqErr) throw busqErr;

    if (Array.isArray(existentes) && existentes.length > 0) {
        const idPrincipal = existentes[0].id;
        const { error: updErr } = await supabaseClient
            .from('nota')
            .update({ puntaje: est.puntaje })
            .eq('id', idPrincipal);

        if (updErr) throw updErr;
    } else {
        const { error: insErr } = await supabaseClient
            .from('nota')
            .insert({
                id_matricula: est.id_matricula,
                id_asignacion_docente: idAsignacionResuelto,
                trimestre: trimestreSeleccionado,
                puntaje: est.puntaje
            });

        if (insErr) throw insErr;
    }
}

async function guardarNotas() {
    if (!idCursoNumero || idCursoNumero <= 0) {
        alert('Curso inválido. Regrese a la lista de clases y vuelva a intentarlo.');
        return;
    }

    const validacionTrim = validarTrimestre(selectTrimestre ? selectTrimestre.value : '1');
    if (!validacionTrim.valido) {
        alert(validacionTrim.error);
        return;
    }

    const trimestreSeleccionado = validacionTrim.valor;
    const idAsignacionResuelto = await resolverAsignacionDocenteSiFalta();

    if (!idAsignacionResuelto || !Number.isInteger(idAsignacionResuelto) || idAsignacionResuelto <= 0) {
        alert('No se pudo identificar una asignación docente válida para esta clase.');
        return;
    }

    if (filasNotas.length === 0) {
        alert('No hay estudiantes para registrar notas.');
        return;
    }

    const matriculasVistas = new Set();
    let notasConValor = 0;

    for (let i = 0; i < filasNotas.length; i++) {
        const idMat = Number(filasNotas[i]?.id_matricula);
        if (!Number.isInteger(idMat) || idMat <= 0 || matriculasVistas.has(idMat)) {
            alert(`Se detectó un registro de estudiante inválido o duplicado en la fila ${i + 1}.`);
            return;
        }
        matriculasVistas.add(idMat);

        const inputEl = document.getElementById(`nota-${i}`);
        const valStr = inputEl ? inputEl.value : '';
        const validacionPuntaje = validarPuntaje(valStr);

        if (!validacionPuntaje.valido) {
            alert(`${filasNotas[i].nombre}: ${validacionPuntaje.error}`);
            if (inputEl) inputEl.focus();
            return;
        }

        filasNotas[i].puntaje = validacionPuntaje.vacio ? null : validacionPuntaje.valor;
        if (filasNotas[i].puntaje !== null) {
            notasConValor++;
        }
    }

    if (notasConValor === 0) {
        alert('Ingrese al menos un puntaje válido antes de guardar.');
        return;
    }

    if (btnGuardar) {
        btnGuardar.disabled = true;
        btnGuardar.textContent = 'Guardando...';
    }

    try {
        for (const est of filasNotas) {
            if (est.puntaje === null) continue;
            await actualizarOInsertarNota(est, trimestreSeleccionado, idAsignacionResuelto);
        }

        alert('¡Notas guardadas y actualizadas exitosamente para el trimestre seleccionado!');
        window.location.href = 'notas_profesor.html';
    } catch (err) {
        console.error('Error guardando notas:', err);
        alert(`Ocurrió un error al guardar las notas: ${err?.message || 'verifique permisos o datos en Supabase'}.`);
        if (btnGuardar) {
            btnGuardar.disabled = false;
            btnGuardar.textContent = 'Guardar Notas';
        }
    }
}

if (verificarSesionProfesor()) {
    if (btnGuardar) {
        btnGuardar.addEventListener('click', guardarNotas);
    }

    if (selectTrimestre) {
        selectTrimestre.addEventListener('change', cargarEstudiantesYNotasTrimestre);
    }

    cargarEstudiantesYNotasTrimestre();
}