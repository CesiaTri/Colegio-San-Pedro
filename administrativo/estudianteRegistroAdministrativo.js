const SUPABASE_URL = 'https://ysodorfyloeodalkkphn.supabase.co';
const SUPABASE_KEY = 'sb_publishable_F_Ro8XGajrgNbBdlRPaTvQ_hZHiOOhO';

const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

// ID del rol Estudiante en la tabla rol: (1, Administrativo), (2, Profesor), (3, Estudiante), (4, Tutor)
const ID_ROL_ESTUDIANTE = 3;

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

// --- SELECCIÓN DE GÉNERO ---
let generoSeleccionado = '';
const botonesGenero = document.querySelectorAll('#grupoGenero .btn-opcion');

botonesGenero.forEach((boton) => {
    boton.addEventListener('click', () => {
        botonesGenero.forEach((b) => b.classList.remove('seleccionado'));
        boton.classList.add('seleccionado');
        generoSeleccionado = boton.dataset.valor;
    });
});

// --- FUNCIONES DE VALIDACIÓN ---
function validarFechaNacimiento(fechaStr) {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(fechaStr)) {
        return 'Ingrese una fecha de nacimiento válida.';
    }

    const [anio, mes, dia] = fechaStr.split('-').map(Number);
    const fecha = new Date(anio, mes - 1, dia);

    if (
        fecha.getFullYear() !== anio ||
        fecha.getMonth() !== mes - 1 ||
        fecha.getDate() !== dia
    ) {
        return 'La fecha de nacimiento no existe en el calendario.';
    }

    const hoy = new Date();
    hoy.setHours(0, 0, 0, 0);

    if (fecha >= hoy) {
        return 'La fecha de nacimiento no puede ser hoy ni una fecha futura.';
    }

    let edad = hoy.getFullYear() - anio;
    const mesActual = hoy.getMonth();
    const diaActual = hoy.getDate();
    if (mesActual < mes - 1 || (mesActual === mes - 1 && diaActual < dia)) {
        edad--;
    }

    // Rango escolar razonable (ajusta si tu colegio tiene otro criterio)
    if (edad < 3 || edad > 25) {
        return 'La edad calculada a partir de la fecha de nacimiento no corresponde a un estudiante válido (3 a 25 años).';
    }

    return null;
}

function validarFormularioEstudiante(datos) {
    // CI: solo dígitos, entre 6 y 12 caracteres
    if (!/^\d{6,12}$/.test(datos.ciRaw)) {
        return 'El CI debe contener solo números (entre 6 y 12 dígitos), sin letras ni símbolos.';
    }

    const ciNumero = Number.parseInt(datos.ciRaw, 10);
    if (!Number.isSafeInteger(ciNumero) || ciNumero <= 0) {
        return 'Ingrese un número de CI válido.';
    }

    // Nombres y apellidos: letras (incluye tildes y ñ) y espacios
    const soloLetrasRegex = /^[A-Za-zÁÉÍÓÚÜáéíóúüÑñ\s'-]{2,80}$/;
    if (!soloLetrasRegex.test(datos.nombres)) {
        return 'Los nombres solo deben contener letras (sin números ni caracteres especiales).';
    }

    if (!soloLetrasRegex.test(datos.apellidos)) {
        return 'Los apellidos solo deben contener letras (sin números ni caracteres especiales).';
    }

    // Género
    if (!['Femenino', 'Masculino'].includes(datos.genero)) {
        return 'Seleccione un género válido (Femenino o Masculino).';
    }

    // Teléfono: 7 a 15 dígitos (opcional + al inicio)
    if (!/^\+?\d{7,15}$/.test(datos.telefono.replace(/[\s-]/g, ''))) {
        return 'Ingrese un teléfono válido (entre 7 y 15 dígitos).';
    }

    // Dirección: mínima longitud para evitar textos vacíos o de 1 carácter
    if (datos.direccion.length < 4 || datos.direccion.length > 150) {
        return 'Ingrese una dirección válida (mínimo 4 caracteres).';
    }

    // Fecha de nacimiento
    const errorFecha = validarFechaNacimiento(datos.fechaNacimiento);
    if (errorFecha) {
        return errorFecha;
    }

    // Correo electrónico
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(datos.correo)) {
        return 'Ingrese un correo electrónico válido (ej. estudiante@colegio.edu.bo).';
    }

    // Código RUDE: numérico, entre 10 y 22 dígitos
    if (!/^\d{10,22}$/.test(datos.codigoRude)) {
        return 'El Código RUDE debe contener solo números (entre 10 y 22 dígitos).';
    }

    return null;
}

// --- GUARDAR ESTUDIANTE EN SUPABASE ---
const formEstudiante = document.getElementById('formEstudiante');
const mensajeAlerta = document.getElementById('mensajeAlerta');
const btnGuardar = document.getElementById('btnGuardar');

function mostrarAlerta(texto, tipo) {
    mensajeAlerta.textContent = texto;
    mensajeAlerta.style.display = 'block';
    mensajeAlerta.className = tipo === 'error'
        ? 'mensaje-alerta alerta-error'
        : 'mensaje-alerta alerta-exito';
}

if (verificarSesionAdmin() && formEstudiante) {
    formEstudiante.addEventListener('submit', async function (event) {
        event.preventDefault();

        const datos = {
            ciRaw: document.getElementById('ci').value.trim(),
            nombres: document.getElementById('nombres').value.trim().replace(/\s+/g, ' '),
            apellidos: document.getElementById('apellidos').value.trim().replace(/\s+/g, ' '),
            genero: generoSeleccionado,
            telefono: document.getElementById('telefono').value.trim(),
            direccion: document.getElementById('direccion').value.trim().replace(/\s+/g, ' '),
            fechaNacimiento: document.getElementById('fecha-nacimiento').value.trim(),
            correo: document.getElementById('correo').value.trim().toLowerCase(),
            codigoRude: document.getElementById('codigo-rude').value.trim()
        };

        mensajeAlerta.style.display = 'none';

        const errorValidacion = validarFormularioEstudiante(datos);
        if (errorValidacion) {
            mostrarAlerta(`No se pudo guardar al estudiante: ${errorValidacion}`, 'error');
            return;
        }

        const ciNumero = Number.parseInt(datos.ciRaw, 10);
        const telefonoLimpio = datos.telefono.replace(/[\s-]/g, '');

        btnGuardar.disabled = true;
        btnGuardar.textContent = 'Guardando...';

        try {
            // Verificar previamente si ya existe correo o RUDE para evitar inserciones parciales
            const { data: correoExistente, error: errCorreo } = await supabaseClient
                .from('usuario')
                .select('ci_persona')
                .eq('correo', datos.correo)
                .maybeSingle();

            if (errCorreo) {
                console.error('Error verificando correo:', errCorreo);
                mostrarAlerta(`Error al validar el correo: ${errCorreo.message}`, 'error');
                return;
            }

            if (correoExistente) {
                mostrarAlerta('No se pudo guardar: el correo electrónico ya está registrado.', 'error');
                return;
            }

            const { data: rudeExistente, error: errRude } = await supabaseClient
                .from('estudiante')
                .select('ci_persona')
                .eq('codigo_rude', datos.codigoRude)
                .maybeSingle();

            if (errRude) {
                console.error('Error verificando código RUDE:', errRude);
                mostrarAlerta(`Error al validar el Código RUDE: ${errRude.message}`, 'error');
                return;
            }

            if (rudeExistente) {
                mostrarAlerta('No se pudo guardar: ya existe un estudiante con ese Código RUDE.', 'error');
                return;
            }

            // 1. Insertar datos en la tabla persona
            const { error: personaError } = await supabaseClient
                .from('persona')
                .insert({
                    ci: ciNumero,
                    nombres: datos.nombres,
                    apellidos: datos.apellidos,
                    telefono: telefonoLimpio,
                    direccion: datos.direccion,
                    fecha_nacimiento: datos.fechaNacimiento,
                    genero: datos.genero
                });

            if (personaError) {
                console.error('Error guardando persona:', personaError);
                if (personaError.code === '23505') {
                    mostrarAlerta('Ya existe una persona registrada con ese CI.', 'error');
                } else {
                    mostrarAlerta(`Error al guardar datos personales: ${personaError.message}`, 'error');
                }
                return;
            }

            // 2. Insertar en la tabla estudiante
            const { error: estudianteError } = await supabaseClient
                .from('estudiante')
                .insert({
                    ci_persona: ciNumero,
                    codigo_rude: datos.codigoRude
                });

            if (estudianteError) {
                console.error('Error guardando estudiante:', estudianteError);
                await supabaseClient.from('persona').delete().eq('ci', ciNumero);
                if (estudianteError.code === '23505') {
                    mostrarAlerta('Ya existe un estudiante registrado con ese CI o Código RUDE.', 'error');
                } else {
                    mostrarAlerta(`Error al registrar estudiante: ${estudianteError.message}`, 'error');
                }
                return;
            }

            // 3. Crear usuario inicial para el estudiante (password inicial = CI)
            const { error: usuarioError } = await supabaseClient
                .from('usuario')
                .insert({
                    correo: datos.correo,
                    password: String(ciNumero),
                    ci_persona: ciNumero,
                    id_rol: ID_ROL_ESTUDIANTE
                });

            if (usuarioError) {
                console.error('Error creando usuario del estudiante:', usuarioError);
                await supabaseClient.from('estudiante').delete().eq('ci_persona', ciNumero);
                await supabaseClient.from('persona').delete().eq('ci', ciNumero);
                if (usuarioError.code === '23505') {
                    mostrarAlerta('El correo electrónico ya está en uso. Se revirtió el registro incompleto.', 'error');
                } else {
                    mostrarAlerta(`Error al crear usuario: ${usuarioError.message}. Se revirtió el registro.`, 'error');
                }
                return;
            }

            mostrarAlerta(
                `¡Estudiante ${datos.nombres} ${datos.apellidos} (CI: ${ciNumero}, RUDE: ${datos.codigoRude}) guardado correctamente! Contraseña inicial: ${ciNumero}`,
                'exito'
            );
            formEstudiante.reset();
            generoSeleccionado = '';
            botonesGenero.forEach((b) => b.classList.remove('seleccionado'));
        } catch (err) {
            console.error('Error inesperado al guardar estudiante:', err);
            mostrarAlerta('Ocurrió un error al comunicarse con Supabase.', 'error');
        } finally {
            btnGuardar.disabled = false;
            btnGuardar.textContent = 'Guardar';
        }
    });
}