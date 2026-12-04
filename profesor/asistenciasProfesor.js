const SUPABASE_URL = 'https://ysodorfyloeodalkkphn.supabase.co';
const SUPABASE_KEY = 'sb_publishable_F_Ro8XGajrgNbBdlRPaTvQ_hZHiOOhO';

const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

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

const ciGuardado = (localStorage.getItem('ci_usuario') || '').trim();
const rolGuardado = (localStorage.getItem('rol_usuario') || '').trim().toLowerCase();

if (!ciGuardado) {
    window.location.href = '../index.html';
} else if (rolGuardado && rolGuardado !== 'profesor') {
    window.location.href = `../${rolGuardado}/perfil_${rolGuardado}.html`;
}

const listaClasesEl = document.querySelector('.lista-clases');

function capitalizarTurno(turno) {
    const limpio = String(turno || '').trim();
    if (!limpio) return 'Sin turno';
    return limpio.charAt(0).toUpperCase() + limpio.slice(1).toLowerCase();
}

function crearTarjetaMensaje(titulo, subtitulo) {
    const tarjeta = document.createElement('div');
    tarjeta.className = 'tarjeta-clase';

    const info = document.createElement('div');
    info.className = 'info-clase';

    const spanTitulo = document.createElement('span');
    spanTitulo.className = 'materia-nombre';
    spanTitulo.textContent = titulo;
    info.appendChild(spanTitulo);

    if (subtitulo) {
        const detalles = document.createElement('div');
        detalles.className = 'detalles-curso';

        const etiqueta = document.createElement('span');
        etiqueta.className = 'etiqueta-info';
        etiqueta.textContent = subtitulo;

        detalles.appendChild(etiqueta);
        info.appendChild(detalles);
    }

    tarjeta.appendChild(info);
    return tarjeta;
}

function renderizarClases(clases) {
    if (!listaClasesEl) return;
    listaClasesEl.innerHTML = '';

    if (!Array.isArray(clases) || clases.length === 0) {
        listaClasesEl.appendChild(
            crearTarjetaMensaje(
                'Sin clases asignadas',
                'No se encontraron materias o cursos para este profesor'
            )
        );
        return;
    }

    clases.forEach((clase) => {
        const materia = String(clase.materia || '').trim() || 'Sin materia';
        const curso = String(clase.curso_etiqueta || '').trim()
            || `${clase.nivel || ''}° ${clase.paralelo || ''}`.trim()
            || 'Sin curso';
        const turno = capitalizarTurno(clase.turno);

        const params = new URLSearchParams({
            asignacion: String(clase.id_asignacion_docente ?? ''),
            curso: String(clase.id_curso ?? ''),
            materia: String(clase.id_materia ?? ''),
            gestion: String(clase.gestion ?? ''),
            nombreMateria: materia,
            nombreCurso: curso,
            turno
        });

        const tarjeta = document.createElement('div');
        tarjeta.className = 'tarjeta-clase';

        const info = document.createElement('div');
        info.className = 'info-clase';

        const spanMateria = document.createElement('span');
        spanMateria.className = 'materia-nombre';
        spanMateria.textContent = materia;

        const detalles = document.createElement('div');
        detalles.className = 'detalles-curso';

        const spanCurso = document.createElement('span');
        spanCurso.className = 'etiqueta-info';
        spanCurso.textContent = `Curso: ${curso}`;

        const spanTurno = document.createElement('span');
        spanTurno.className = 'etiqueta-info';
        spanTurno.textContent = `Turno: ${turno}`;

        detalles.appendChild(spanCurso);
        detalles.appendChild(spanTurno);
        info.appendChild(spanMateria);
        info.appendChild(detalles);

        const acciones = document.createElement('div');
        acciones.className = 'acciones-clase';

        const linkVer = document.createElement('a');
        linkVer.href = `ver_asistencias_profesor.html?${params.toString()}`;
        linkVer.className = 'btn-accion btn-ver';
        linkVer.textContent = 'Ver';

        const linkRegistrar = document.createElement('a');
        linkRegistrar.href = `registrar_asistencias_profesor.html?${params.toString()}`;
        linkRegistrar.className = 'btn-accion btn-registrar';
        linkRegistrar.textContent = 'Registrar';

        acciones.appendChild(linkVer);
        acciones.appendChild(linkRegistrar);

        tarjeta.appendChild(info);
        tarjeta.appendChild(acciones);
        listaClasesEl.appendChild(tarjeta);
    });
}

async function cargarClasesAsistencia() {
    if (!ciGuardado || !listaClasesEl) return;

    listaClasesEl.innerHTML = '';
    listaClasesEl.appendChild(crearTarjetaMensaje('Cargando clases...', ''));

    try {
        const filtroCi = /^\d+$/.test(ciGuardado) ? Number.parseInt(ciGuardado, 10) : ciGuardado;

        const { data, error } = await supabaseClient
            .from('vista_clases_profesor')
            .select('id_asignacion_docente, id_profesor, ci_persona, id_materia, materia, id_curso, turno, grado, nivel, paralelo, curso_etiqueta, gestion')
            .eq('ci_persona', filtroCi)
            .order('id_asignacion_docente', { ascending: true });

        if (error) {
            console.error('Error consultando vista_clases_profesor:', error);
            listaClasesEl.innerHTML = '';
            listaClasesEl.appendChild(
                crearTarjetaMensaje('Error al cargar las clases', 'Intenta recargar la página')
            );
            return;
        }

        renderizarClases(data || []);
    } catch (err) {
        console.error('Error inesperado al cargar clases de asistencia:', err);
        listaClasesEl.innerHTML = '';
        listaClasesEl.appendChild(
            crearTarjetaMensaje('Error al cargar las clases', 'Intenta recargar la página')
        );
    }
}

if (ciGuardado && (!rolGuardado || rolGuardado === 'profesor')) {
    cargarClasesAsistencia();
}