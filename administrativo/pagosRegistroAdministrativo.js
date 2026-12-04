const SUPABASE_URL = 'https://ysodorfyloeodalkkphn.supabase.co';
const SUPABASE_KEY = 'sb_publishable_F_Ro8XGajrgNbBdlRPaTvQ_hZHiOOhO';

const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

const PENSION_MENSUAL_BS = 1000.00;
const MONTO_MAXIMO_BS = 100000.00;
const MESES_LECTIVOS = [
    { indice: 1, mesCalendario: 2, nombre: 'Febrero' },
    { indice: 2, mesCalendario: 3, nombre: 'Marzo' },
    { indice: 3, mesCalendario: 4, nombre: 'Abril' },
    { indice: 4, mesCalendario: 5, nombre: 'Mayo' },
    { indice: 5, mesCalendario: 6, nombre: 'Junio' },
    { indice: 6, mesCalendario: 7, nombre: 'Julio' },
    { indice: 7, mesCalendario: 8, nombre: 'Agosto' },
    { indice: 8, mesCalendario: 9, nombre: 'Septiembre' },
    { indice: 9, mesCalendario: 10, nombre: 'Octubre' },
    { indice: 10, mesCalendario: 11, nombre: 'Noviembre' }
];

// --- MENÚ LATERAL Y SUBMENÚS ---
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

// --- VERIFICAR SESIÓN ADMINISTRATIVA ---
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

// --- FECHA DE HOY POR DEFECTO ---
const inputFechaPago = document.getElementById('fecha-pago');

function establecerFechaHoy() {
    const hoy = new Date();
    const anio = hoy.getFullYear();
    const mes = String(hoy.getMonth() + 1).padStart(2, '0');
    const dia = String(hoy.getDate()).padStart(2, '0');
    inputFechaPago.value = `${anio}-${mes}-${dia}`;
    return anio;
}

const anioActual = establecerFechaHoy();

// --- FUNCIONES DE VALIDACIÓN ---
function validarCiFormato(ciRaw) {
    const limpio = String(ciRaw || '').trim();
    if (!/^\d{6,12}$/.test(limpio)) {
        return { valido: false, ciNumero: null, error: 'El CI debe contener solo números (entre 6 y 12 dígitos).' };
    }
    const ciNumero = Number.parseInt(limpio, 10);
    if (!Number.isSafeInteger(ciNumero) || ciNumero <= 0) {
        return { valido: false, ciNumero: null, error: 'Ingrese un número de CI válido.' };
    }
    return { valido: true, ciNumero, error: null };
}

function validarConcepto(conceptoRaw) {
    const limpio = String(conceptoRaw || '').trim().replace(/\s+/g, ' ');
    if (limpio.length < 3) {
        return { valido: false, valor: '', error: 'El concepto debe tener al menos 3 caracteres.' };
    }
    if (limpio.length > 100) {
        return { valido: false, valor: '', error: 'El concepto no puede superar los 100 caracteres.' };
    }
    if (!/^[A-Za-zÁÉÍÓÚÜáéíóúüÑñ0-9\s.,/()-]+$/.test(limpio)) {
        return { valido: false, valor: '', error: 'El concepto contiene caracteres no permitidos.' };
    }
    return { valido: true, valor: limpio, error: null };
}

function validarMonto(montoRaw) {
    const texto = String(montoRaw ?? '').trim().replace(',', '.');
    if (!/^\d+(\.\d{1,2})?$/.test(texto)) {
        return { valido: false, valor: null, error: 'Ingrese un monto numérico válido con hasta 2 decimales (ej. 350.00).' };
    }
    const numero = Number.parseFloat(texto);
    if (!Number.isFinite(numero) || numero <= 0) {
        return { valido: false, valor: null, error: 'El monto debe ser mayor que 0.' };
    }
    if (numero > MONTO_MAXIMO_BS) {
        return { valido: false, valor: null, error: `El monto no puede superar Bs ${MONTO_MAXIMO_BS.toFixed(2)}.` };
    }
    return { valido: true, valor: Number(numero.toFixed(2)), error: null };
}

function validarFechaPago(fechaStr) {
    const texto = String(fechaStr || '').trim();
    if (!/^\d{4}-\d{2}-\d{2}$/.test(texto)) {
        return 'Ingrese una fecha de pago válida.';
    }
    const [anio, mes, dia] = texto.split('-').map(Number);
    const fecha = new Date(anio, mes - 1, dia);

    if (
        fecha.getFullYear() !== anio ||
        fecha.getMonth() !== mes - 1 ||
        fecha.getDate() !== dia
    ) {
        return 'La fecha de pago no existe en el calendario.';
    }

    const hoy = new Date();
    hoy.setHours(23, 59, 59, 999);
    if (fecha > hoy) {
        return 'La fecha de pago no puede ser una fecha futura.';
    }

    if (anio < 2000 || anio > 2100) {
        return 'El año de la fecha de pago debe estar entre 2000 y 2100.';
    }

    return null;
}

// --- VERIFICAR ESTUDIANTE, MATRÍCULA Y MESES ADEUDADOS ---
const inputCiEstudiante = document.getElementById('ci-estudiante');
const estadoCiAlumno = document.getElementById('estadoCiAlumno');
const estadoDeudaAlumno = document.getElementById('estadoDeudaAlumno');

function marcarEstadoCiAlumno(tipo, texto) {
    inputCiEstudiante.classList.remove('ci-invalido', 'ci-valido');
    estadoCiAlumno.classList.remove('error', 'ok', 'pendiente');

    if (tipo === 'error') {
        inputCiEstudiante.classList.add('ci-invalido');
        estadoCiAlumno.classList.add('error');
    } else if (tipo === 'ok') {
        inputCiEstudiante.classList.add('ci-valido');
        estadoCiAlumno.classList.add('ok');
    } else {
        estadoCiAlumno.classList.add('pendiente');
    }

    estadoCiAlumno.textContent = texto || '';
}

function mostrarEstadoDeuda(tipo, texto) {
    if (!estadoDeudaAlumno) return;
    estadoDeudaAlumno.classList.remove('error', 'ok', 'pendiente');

    if (tipo === 'error') {
        estadoDeudaAlumno.classList.add('error');
    } else if (tipo === 'ok') {
        estadoDeudaAlumno.classList.add('ok');
    } else {
        estadoDeudaAlumno.classList.add('pendiente');
    }

    estadoDeudaAlumno.textContent = texto || '';
}

function detectarMesCalendarioPago(pago) {
    const concepto = String(pago.concepto || '').toLowerCase();

    const matchMesNum = concepto.match(/\bmes\s*([1-9]|10)\b/);
    if (matchMesNum) {
        return Number.parseInt(matchMesNum[1], 10) + 1;
    }

    const nombresMes = [
        { patron: /\bfebrero\b/, mes: 2 },
        { patron: /\bmarzo\b/, mes: 3 },
        { patron: /\babril\b/, mes: 4 },
        { patron: /\bmayo\b/, mes: 5 },
        { patron: /\bjunio\b/, mes: 6 },
        { patron: /\bjulio\b/, mes: 7 },
        { patron: /\bagosto\b/, mes: 8 },
        { patron: /\b(septiembre|setiembre)\b/, mes: 9 },
        { patron: /\boctubre\b/, mes: 10 },
        { patron: /\bnoviembre\b/, mes: 11 }
    ];

    for (const item of nombresMes) {
        if (item.patron.test(concepto)) {
            return item.mes;
        }
    }

    return null;
}

async function calcularSituacionPagosMatricula(idMatricula) {
    const { data: pagos, error } = await supabaseClient
        .from('pago')
        .select('monto, concepto, fecha_pago')
        .eq('id_matricula', idMatricula);

    if (error) {
        return { error };
    }

    const listaPagos = pagos || [];
    const totalPagado = listaPagos.reduce((acc, p) => acc + (Number(p.monto) || 0), 0);

    const mesesPorMonto = Math.min(10, Math.max(0, Math.floor(totalPagado / PENSION_MENSUAL_BS)));

    const mesesExplicitos = listaPagos
        .map(detectarMesCalendarioPago)
        .filter((mes) => mes >= 2 && mes <= 11);

    const maxMesExplicito = mesesExplicitos.length > 0 ? Math.max(...mesesExplicitos) : 1;
    const indiceExplicito = Math.max(0, maxMesExplicito - 1);

    const mesesCubiertos = Math.max(mesesPorMonto, indiceExplicito);
    const pagadoHastaNoviembre = mesesCubiertos >= 10;
    const siguienteMes = !pagadoHastaNoviembre ? MESES_LECTIVOS[mesesCubiertos] : null;

    return {
        error: null,
        totalPagado,
        mesesCubiertos,
        pagadoHastaNoviembre,
        mesDesdeQueDebe: siguienteMes ? siguienteMes.nombre : null
    };
}

async function obtenerMatriculaActivaEstudiante(idEstudiante, gestionPreferida) {
    const { data: matriculas, error } = await supabaseClient
        .from('matricula')
        .select('id, id_curso, gestion, estado')
        .eq('id_estudiante', idEstudiante)
        .order('gestion', { ascending: false })
        .order('id', { ascending: false });

    if (error) {
        return { matricula: null, error };
    }

    if (!matriculas || matriculas.length === 0) {
        return { matricula: null, error: null };
    }

    const matriculaGestion = matriculas.find((m) => Number(m.gestion) === Number(gestionPreferida));
    return { matricula: matriculaGestion || matriculas[0], error: null };
}

async function verificarEstudianteYMatricula(ciRaw) {
    const validacionCi = validarCiFormato(ciRaw);
    if (!validacionCi.valido) {
        marcarEstadoCiAlumno('error', validacionCi.error);
        mostrarEstadoDeuda('pendiente', '');
        return { valido: false, ci: null, idEstudiante: null, matricula: null };
    }

    const ciNumero = validacionCi.ciNumero;
    marcarEstadoCiAlumno('pendiente', 'Verificando estudiante y matrícula...');
    mostrarEstadoDeuda('pendiente', '');

    try {
        const { data: estData, error: estError } = await supabaseClient
            .from('estudiante')
            .select('id, ci_persona')
            .eq('ci_persona', ciNumero)
            .maybeSingle();

        if (estError || !estData) {
            marcarEstadoCiAlumno('error', `No existe un estudiante registrado con el CI ${ciNumero}.`);
            mostrarEstadoDeuda('pendiente', '');
            return { valido: false, ci: ciNumero, idEstudiante: null, matricula: null };
        }

        const { data: perData } = await supabaseClient
            .from('persona')
            .select('nombres, apellidos')
            .eq('ci', ciNumero)
            .maybeSingle();

        const nombreAlumno = perData
            ? `${perData.nombres || ''} ${perData.apellidos || ''}`.trim()
            : `CI ${ciNumero}`;

        const gestionConsultada = /^\d{4}-\d{2}-\d{2}$/.test(inputFechaPago.value.trim())
            ? Number.parseInt(inputFechaPago.value.slice(0, 4), 10) || anioActual
            : anioActual;

        const { matricula, error: matError } = await obtenerMatriculaActivaEstudiante(
            estData.id,
            gestionConsultada
        );

        if (matError) {
            marcarEstadoCiAlumno('error', 'Error al consultar la matrícula del estudiante.');
            mostrarEstadoDeuda('pendiente', '');
            return { valido: false, ci: ciNumero, idEstudiante: estData.id, matricula: null };
        }

        if (!matricula) {
            marcarEstadoCiAlumno(
                'error',
                `El estudiante ${nombreAlumno} no tiene matrícula registrada.`
            );
            mostrarEstadoDeuda('pendiente', '');
            return { valido: false, ci: ciNumero, idEstudiante: estData.id, matricula: null };
        }

        marcarEstadoCiAlumno(
            'ok',
            `${nombreAlumno} — Matrícula #${matricula.id} (Gestión ${matricula.gestion}, Estado: ${matricula.estado})`
        );

        const situacion = await calcularSituacionPagosMatricula(matricula.id);
        if (situacion.error) {
            mostrarEstadoDeuda('error', 'No se pudo consultar el historial de pagos de la matrícula.');
        } else if (situacion.pagadoHastaNoviembre) {
            mostrarEstadoDeuda(
                'ok',
                `Sin meses pendientes: pagado hasta Noviembre (Total pagado: Bs ${situacion.totalPagado.toFixed(2)}).`
            );
        } else {
            mostrarEstadoDeuda(
                'error',
                `Debe desde el mes de ${situacion.mesDesdeQueDebe} (Total pagado: Bs ${situacion.totalPagado.toFixed(2)}).`
            );
        }

        return { valido: true, ci: ciNumero, idEstudiante: estData.id, matricula };
    } catch (err) {
        console.error('Error verificando estudiante/matrícula:', err);
        marcarEstadoCiAlumno('error', 'Error al consultar Supabase.');
        mostrarEstadoDeuda('pendiente', '');
        return { valido: false, ci: null, idEstudiante: null, matricula: null };
    }
}

let timerCi;
inputCiEstudiante.addEventListener('input', () => {
    clearTimeout(timerCi);
    if (!inputCiEstudiante.value.trim()) {
        marcarEstadoCiAlumno('pendiente', '');
        mostrarEstadoDeuda('pendiente', '');
        return;
    }
    timerCi = setTimeout(() => verificarEstudianteYMatricula(inputCiEstudiante.value), 350);
});

inputCiEstudiante.addEventListener('blur', () => {
    clearTimeout(timerCi);
    if (inputCiEstudiante.value.trim()) {
        verificarEstudianteYMatricula(inputCiEstudiante.value);
    }
});

inputFechaPago.addEventListener('change', () => {
    if (inputCiEstudiante.value.trim()) {
        verificarEstudianteYMatricula(inputCiEstudiante.value);
    }
});

// --- GUARDAR PAGO EN SUPABASE ---
const formPago = document.getElementById('formPago');
const mensajeAlerta = document.getElementById('mensajeAlerta');
const btnGuardar = document.getElementById('btnGuardar');

function mostrarAlerta(texto, tipo) {
    mensajeAlerta.textContent = texto;
    mensajeAlerta.style.display = 'block';
    mensajeAlerta.className = tipo === 'error'
        ? 'mensaje-alerta alerta-error'
        : 'mensaje-alerta alerta-exito';
}

if (verificarSesionAdmin() && formPago) {
    formPago.addEventListener('submit', async function (event) {
        event.preventDefault();

        const ciRaw = inputCiEstudiante.value.trim();
        const conceptoRaw = document.getElementById('concepto').value;
        const montoRaw = document.getElementById('monto').value;
        const fechaPago = inputFechaPago.value.trim();

        mensajeAlerta.style.display = 'none';

        const validacionCi = validarCiFormato(ciRaw);
        if (!validacionCi.valido) {
            mostrarAlerta(`No se pudo guardar el pago: ${validacionCi.error}`, 'error');
            return;
        }

        const validacionConcepto = validarConcepto(conceptoRaw);
        if (!validacionConcepto.valido) {
            mostrarAlerta(`No se pudo guardar el pago: ${validacionConcepto.error}`, 'error');
            return;
        }

        const validacionMonto = validarMonto(montoRaw);
        if (!validacionMonto.valido) {
            mostrarAlerta(`No se pudo guardar el pago: ${validacionMonto.error}`, 'error');
            return;
        }

        const errorFecha = validarFechaPago(fechaPago);
        if (errorFecha) {
            mostrarAlerta(`No se pudo guardar el pago: ${errorFecha}`, 'error');
            return;
        }

        btnGuardar.disabled = true;
        btnGuardar.textContent = 'Guardando...';

        try {
            const verificacion = await verificarEstudianteYMatricula(ciRaw);
            if (!verificacion.valido || !verificacion.matricula) {
                mostrarAlerta(
                    'No se pudo guardar el pago: verifique el CI del estudiante y asegúrese de que tenga una matrícula registrada.',
                    'error'
                );
                return;
            }

            const montoRedondeado = validacionMonto.valor;
            const conceptoLimpio = validacionConcepto.valor;

            // 1. Insertar pago en la tabla pago
            const { error: pagoError } = await supabaseClient
                .from('pago')
                .insert({
                    id_matricula: verificacion.matricula.id,
                    concepto: conceptoLimpio,
                    monto: montoRedondeado,
                    fecha_pago: fechaPago
                });

            if (pagoError) {
                console.error('Error guardando pago:', pagoError);
                mostrarAlerta(`Error al guardar el pago: ${pagoError.message}`, 'error');
                return;
            }

            // 2. Verificar si ya está pagado hasta noviembre para marcar la matrícula como 'Pagado'
            const nuevaSituacion = await calcularSituacionPagosMatricula(verificacion.matricula.id);
            let detalleEstado = `Estado matrícula: ${verificacion.matricula.estado}`;

            if (!nuevaSituacion.error) {
                if (nuevaSituacion.pagadoHastaNoviembre) {
                    const { error: estadoError } = await supabaseClient
                        .from('matricula')
                        .update({ estado: 'Pagado' })
                        .eq('id', verificacion.matricula.id);

                    if (estadoError) {
                        console.warn('Pago guardado, pero no se pudo actualizar el estado de la matrícula:', estadoError);
                        detalleEstado = 'Pagado hasta Noviembre (no se pudo actualizar el estado en BD)';
                    } else {
                        detalleEstado = 'Estado matrícula: Pagado (cubierto hasta Noviembre)';
                    }
                } else {
                    detalleEstado = `Matrícula aún pendiente (debe desde ${nuevaSituacion.mesDesdeQueDebe})`;
                }
            }

            mostrarAlerta(
                `¡Pago de Bs ${montoRedondeado.toFixed(2)} por "${conceptoLimpio}" (CI: ${verificacion.ci}, Matrícula #${verificacion.matricula.id}) guardado correctamente! ${detalleEstado}.`,
                'exito'
            );

            formPago.reset();
            marcarEstadoCiAlumno('pendiente', '');
            mostrarEstadoDeuda('pendiente', '');
            establecerFechaHoy();
        } catch (err) {
            console.error('Error inesperado al guardar pago:', err);
            mostrarAlerta('Ocurrió un error al comunicarse con Supabase.', 'error');
        } finally {
            btnGuardar.disabled = false;
            btnGuardar.textContent = 'Guardar';
        }
    });
}