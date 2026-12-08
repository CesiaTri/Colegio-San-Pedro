const SUPABASE_URL = 'https://ysodorfyloeodalkkphn.supabase.co';
const SUPABASE_KEY = 'sb_publishable_F_Ro8XGajrgNbBdlRPaTvQ_hZHiOOhO';

const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

// ID del rol Profesor en la tabla rol: (1, Administrativo), (2, Profesor), (3, Estudiante), (4, Tutor)
const ID_ROL_PROFESOR = 2;
const CACHE_MATERIAS_PROFESOR = 'cache_materias_registro_profesor_san_pedro';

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

// --- SELECT DE ESPECIALIDAD / MATERIAS ---
const selectEspecialidad = document.getElementById('especialidad');

function actualizarEstiloSeleccionMateria() {
    if (!selectEspecialidad) return;
    if (selectEspecialidad.value) {
        selectEspecialidad.classList.add('seleccionada');
    } else {
        selectEspecialidad.classList.remove('seleccionada');
    }
}

function poblarSelectMaterias(listaNombres) {
    if (!selectEspecialidad) return;

    const valorPrevio = selectEspecialidad.value;
    const unicosOrdenados = Array.from(
        new Set(
            (listaNombres || [])
                .map((m) => String(m || '').trim())
                .filter((m) => m.length > 0 && m !== '—')
        )
    ).sort((a, b) => a.localeCompare(b, 'es', { sensitivity: 'base' }));

    selectEspecialidad.innerHTML = '<option value="">Seleccione una materia...</option>';

    unicosOrdenados.forEach((nombreMateria) => {
        const option = document.createElement('option');
        option.value = nombreMateria;
        option.textContent = nombreMateria;
        selectEspecialidad.appendChild(option);
    });

    if (valorPrevio && unicosOrdenados.includes(valorPrevio)) {
        selectEspecialidad.value = valorPrevio;
    }

    actualizarEstiloSeleccionMateria();
}

async function cargarMateriasDelColegio() {
    if (!selectEspecialidad) return;

    try {
        const cached = localStorage.getItem(CACHE_MATERIAS_PROFESOR);
        if (cached) {
            poblarSelectMaterias(JSON.parse(cached));
        }
    } catch (_) {
        // Ignorar errores de caché
    }

    try {
        const { data: materiasCatalogo, error: matError } = await supabaseClient
            .from('materia')
            .select('nombre')
            .order('nombre');

        const nombres = [];
        if (!matError && Array.isArray(materiasCatalogo)) {
            materiasCatalogo.forEach((m) => {
                if (m.nombre) nombres.push(m.nombre);
            });
        }

        if (nombres.length === 0) {
            const { data: vistaFilas } = await supabaseClient
                .from('vista_reporte_profesores_administrativo')
                .select('materia');

            (vistaFilas || []).forEach((fila) => {
                if (fila.materia) nombres.push(fila.materia);
            });
        }

        if (nombres.length > 0) {
            poblarSelectMaterias(nombres);
            try {
                localStorage.setItem(CACHE_MATERIAS_PROFESOR, JSON.stringify(nombres));
            } catch (_) {
                // Ignorar errores de caché
            }
        } else if (!selectEspecialidad.options.length || selectEspecialidad.options[0].value === 'Cargando materias...') {
            selectEspecialidad.innerHTML = '<option value="">No hay materias disponibles</option>';
        }
    } catch (err) {
        console.error('Error cargando materias:', err);
        if (!selectEspecialidad.options.length || selectEspecialidad.options[0].value === 'Cargando materias...') {
            selectEspecialidad.innerHTML = '<option value="">Error al cargar materias</option>';
        }
    }
}

if (selectEspecialidad) {
    selectEspecialidad.addEventListener('change', actualizarEstiloSeleccionMateria);
}

// --- FUNCIONES DE VALIDACIÓN ---
function normalizarEspacios(valor) {
    return String(valor || '').trim().replace(/\s+/g, ' ');
}

function validarCi(ciRaw) {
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

function validarNombrePersona(valorRaw, etiqueta) {
    const limpio = normalizarEspacios(valorRaw);
    if (limpio.length < 2 || limpio.length > 80) {
        return { valido: false, valor: '', error: `${etiqueta} debe tener entre 2 y 80 caracteres.` };
    }
    if (!/^[A-Za-zÁÉÍÓÚÜáéíóúüÑñ]+(?:[\s'-][A-Za-zÁÉÍÓÚÜáéíóúüÑñ]+)*$/.test(limpio)) {
        return { valido: false, valor: '', error: `${etiqueta} solo puede contener letras y espacios válidos.` };
    }
    return { valido: true, valor: limpio, error: null };
}

function validarTelefono(telRaw) {
    const limpio = normalizarEspacios(telRaw);
    if (!/^[0-9+\-\s()]{7,18}$/.test(limpio)) {
        return { valido: false, valor: '', error: 'Ingrese un número de teléfono válido (entre 7 y 18 caracteres).' };
    }
    const soloDigitos = limpio.replace(/\D/g, '');
    if (soloDigitos.length < 7 || soloDigitos.length > 15) {
        return { valido: false, valor: '', error: 'El teléfono debe tener entre 7 y 15 dígitos.' };
    }
    if (/^(\d)\1+$/.test(soloDigitos)) {
        return { valido: false, valor: '', error: 'Ingrese un número de teléfono real, no dígitos repetidos.' };
    }
    return { valido: true, valor: limpio, error: null };
}

function validarDireccion(dirRaw) {
    const limpio = normalizarEspacios(dirRaw);
    if (limpio.length < 4 || limpio.length > 150) {
        return { valido: false, valor: '', error: 'La dirección debe tener entre 4 y 150 caracteres.' };
    }
    if (!/[A-Za-zÁÉÍÓÚÜáéíóúüÑñ]/.test(limpio)) {
        return { valido: false, valor: '', error: 'La dirección debe incluir texto descriptivo.' };
    }
    if (!/^[A-Za-zÁÉÍÓÚÜáéíóúüÑñ0-9\s#.,°/-]+$/.test(limpio)) {
        return { valido: false, valor: '', error: 'La dirección contiene caracteres no permitidos.' };
    }
    return { valido: true, valor: limpio, error: null };
}

function validarCorreo(correoRaw) {
    const limpio = String(correoRaw || '').trim().toLowerCase();
    if (limpio.length < 6 || limpio.length > 120) {
        return { valido: false, valor: '', error: 'Ingrese un correo electrónico válido.' };
    }
    if (!/^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,10}$/.test(limpio)) {
        return { valido: false, valor: '', error: 'Ingrese un correo electrónico con formato válido (ej. profesor@colegio.edu.bo).' };
    }
    return { valido: true, valor: limpio, error: null };
}

function validarEspecialidad(espRaw) {
    const limpio = normalizarEspacios(espRaw);
    if (!limpio) {
        return { valido: false, valor: '', error: 'Seleccione una materia como especialidad.' };
    }
    if (limpio.length < 2 || limpio.length > 100) {
        return { valido: false, valor: '', error: 'La especialidad debe tener entre 2 y 100 caracteres.' };
    }
    return { valido: true, valor: limpio, error: null };
}

// --- GUARDAR PROFESOR EN SUPABASE ---
const formProfesor = document.getElementById('formProfesor');
const mensajeAlerta = document.getElementById('mensajeAlerta');
const btnGuardar = document.getElementById('btnGuardar');

function mostrarAlerta(texto, tipo) {
    mensajeAlerta.textContent = texto;
    mensajeAlerta.style.display = 'block';
    mensajeAlerta.className = tipo === 'error'
        ? 'mensaje-alerta alerta-error'
        : 'mensaje-alerta alerta-exito';
}

if (verificarSesionAdmin()) {
    cargarMateriasDelColegio();
}

if (verificarSesionAdmin() && formProfesor) {
    formProfesor.addEventListener('submit', async function (event) {
        event.preventDefault();

        const ciRaw = document.getElementById('ci').value;
        const nombresRaw = document.getElementById('nombres').value;
        const apellidosRaw = document.getElementById('apellidos').value;
        const telefonoRaw = document.getElementById('telefono').value;
        const direccionRaw = document.getElementById('direccion').value;
        const correoRaw = document.getElementById('correo').value;
        const especialidadRaw = selectEspecialidad ? selectEspecialidad.value : '';

        mensajeAlerta.style.display = 'none';

        const validacionCi = validarCi(ciRaw);
        if (!validacionCi.valido) {
            mostrarAlerta(`No se pudo guardar al profesor: ${validacionCi.error}`, 'error');
            return;
        }

        const validacionNombres = validarNombrePersona(nombresRaw, 'Los nombres');
        if (!validacionNombres.valido) {
            mostrarAlerta(`No se pudo guardar al profesor: ${validacionNombres.error}`, 'error');
            return;
        }

        const validacionApellidos = validarNombrePersona(apellidosRaw, 'Los apellidos');
        if (!validacionApellidos.valido) {
            mostrarAlerta(`No se pudo guardar al profesor: ${validacionApellidos.error}`, 'error');
            return;
        }

        const validacionTelefono = validarTelefono(telefonoRaw);
        if (!validacionTelefono.valido) {
            mostrarAlerta(`No se pudo guardar al profesor: ${validacionTelefono.error}`, 'error');
            return;
        }

        const validacionDireccion = validarDireccion(direccionRaw);
        if (!validacionDireccion.valido) {
            mostrarAlerta(`No se pudo guardar al profesor: ${validacionDireccion.error}`, 'error');
            return;
        }

        const validacionCorreo = validarCorreo(correoRaw);
        if (!validacionCorreo.valido) {
            mostrarAlerta(`No se pudo guardar al profesor: ${validacionCorreo.error}`, 'error');
            return;
        }

        const validacionEspecialidad = validarEspecialidad(especialidadRaw);
        if (!validacionEspecialidad.valido) {
            mostrarAlerta(`No se pudo guardar al profesor: ${validacionEspecialidad.error}`, 'error');
            return;
        }

        const ciNumero = validacionCi.ciNumero;
        const nombres = validacionNombres.valor;
        const apellidos = validacionApellidos.valor;
        const telefono = validacionTelefono.valor;
        const direccion = validacionDireccion.valor;
        const correo = validacionCorreo.valor;
        const especialidad = validacionEspecialidad.valor;

        btnGuardar.disabled = true;
        btnGuardar.textContent = 'Guardando...';

        try {
            // 1. Insertar o actualizar en persona
            const { error: personaError } = await supabaseClient
                .from('persona')
                .upsert({
                    ci: ciNumero,
                    nombres,
                    apellidos,
                    telefono,
                    direccion
                }, { onConflict: 'ci' });

            if (personaError) {
                console.error('Error guardando persona:', personaError);
                mostrarAlerta(`Error al guardar datos personales: ${personaError.message}`, 'error');
                return;
            }

            // 2. Revisar si ya existe en profesor; si no, insertar; si ya existe, actualizar especialidad
            const { data: profExistente, error: consultaProfError } = await supabaseClient
                .from('profesor')
                .select('id, ci_persona')
                .eq('ci_persona', ciNumero)
                .maybeSingle();

            if (consultaProfError) {
                console.error('Error consultando profesor:', consultaProfError);
                mostrarAlerta(`Error al verificar profesor: ${consultaProfError.message}`, 'error');
                return;
            }

            if (!profExistente) {
                const { error: profError } = await supabaseClient
                    .from('profesor')
                    .insert({
                        ci_persona: ciNumero,
                        especialidad
                    });

                if (profError) {
                    console.error('Error guardando profesor:', profError);
                    mostrarAlerta(`Error al registrar profesor: ${profError.message}`, 'error');
                    return;
                }
            } else {
                const { error: updateProfError } = await supabaseClient
                    .from('profesor')
                    .update({
                        especialidad
                    })
                    .eq('id', profExistente.id);

                if (updateProfError) {
                    console.error('Error actualizando profesor:', updateProfError);
                    mostrarAlerta(`Error al actualizar especialidad del profesor: ${updateProfError.message}`, 'error');
                    return;
                }
            }

            // 3. Crear usuario inicial para el profesor (contraseña por defecto = CI, rol = 2 Profesor)
            const { data: usuarioExistente } = await supabaseClient
                .from('usuario')
                .select('ci_persona')
                .eq('ci_persona', ciNumero)
                .maybeSingle();

            if (!usuarioExistente) {
                const { error: usuarioError } = await supabaseClient
                    .from('usuario')
                    .insert({
                        correo,
                        password: String(ciNumero),
                        ci_persona: ciNumero,
                        id_rol: ID_ROL_PROFESOR
                    });

                if (usuarioError) {
                    console.error('Error creando usuario del profesor:', usuarioError);
                    if (usuarioError.code === '23505') {
                        mostrarAlerta('El profesor se registró, pero el correo electrónico ya está en uso.', 'error');
                    } else {
                        mostrarAlerta(`El profesor se registró, pero hubo un error con su usuario: ${usuarioError.message}`, 'error');
                    }
                    return;
                }
            }

            mostrarAlerta(`¡Profesor ${nombres} ${apellidos} (${especialidad}) guardado correctamente! Contraseña inicial: ${ciNumero}`, 'exito');
            formProfesor.reset();
            actualizarEstiloSeleccionMateria();
        } catch (err) {
            console.error('Error inesperado al guardar profesor:', err);
            mostrarAlerta('Ocurrió un error al comunicarse con Supabase.', 'error');
        } finally {
            btnGuardar.disabled = false;
            btnGuardar.textContent = 'Guardar';
        }
    });
}