const SUPABASE_URL = 'https://ysodorfyloeodalkkphn.supabase.co';
const SUPABASE_KEY = 'sb_publishable_F_Ro8XGajrgNbBdlRPaTvQ_hZHiOOhO';

const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

// ID del rol Tutor en la tabla rol: (1, Administrativo), (2, Estudiante), (3, Profesor), (4, Tutor)
const ID_ROL_TUTOR = 4;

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

// --- FUNCIONES DE VALIDACIÓN ---
function normalizarEspacios(valor) {
    return String(valor || '').trim().replace(/\s+/g, ' ');
}

function validarCi(ciRaw, etiqueta = 'CI') {
    const limpio = String(ciRaw || '').trim();
    if (!/^\d{6,12}$/.test(limpio)) {
        return { valido: false, ciNumero: null, error: `${etiqueta} debe contener solo números (entre 6 y 12 dígitos).` };
    }
    const ciNumero = Number.parseInt(limpio, 10);
    if (!Number.isSafeInteger(ciNumero) || ciNumero <= 0) {
        return { valido: false, ciNumero: null, error: `Ingrese un ${etiqueta} válido.` };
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
        return { valido: false, valor: '', error: 'Ingrese un correo electrónico con formato válido (ej. tutor@colegio.edu.bo).' };
    }
    return { valido: true, valor: limpio, error: null };
}

function validarParentesco(relRaw) {
    const limpio = normalizarEspacios(relRaw);
    if (limpio.length < 2 || limpio.length > 50) {
        return { valido: false, valor: '', error: 'La relación con el estudiante debe tener entre 2 y 50 caracteres.' };
    }
    if (!/^[A-Za-zÁÉÍÓÚÜáéíóúüÑñ\s/()-]+$/.test(limpio)) {
        return { valido: false, valor: '', error: 'La relación con el estudiante solo puede contener letras y separadores válidos.' };
    }
    return { valido: true, valor: limpio, error: null };
}

// --- VERIFICADOR DE CI DE ALUMNOS ---
const selectCantidadHijos = document.getElementById('cantidad-hijos');
const contenedorHijos = document.getElementById('contenedorHijos');

function marcarEstadoCiAlumno(inputEl, estadoEl, tipo, texto) {
    inputEl.classList.remove('ci-invalido', 'ci-valido');
    estadoEl.classList.remove('error', 'ok', 'pendiente');

    if (tipo === 'error') {
        inputEl.classList.add('ci-invalido');
        estadoEl.classList.add('error');
    } else if (tipo === 'ok') {
        inputEl.classList.add('ci-valido');
        estadoEl.classList.add('ok');
    } else {
        estadoEl.classList.add('pendiente');
    }

    estadoEl.textContent = texto || '';
}

async function verificarCiEstudianteEnBD(indice) {
    const inputCi = document.getElementById(`ci-estudiante-${indice}`);
    const estadoEl = document.getElementById(`estado-ci-${indice}`);
    if (!inputCi || !estadoEl) return { valido: false, ci: null, idEstudiante: null };

    const validacionCi = validarCi(inputCi.value, 'El CI del estudiante');
    if (!validacionCi.valido) {
        marcarEstadoCiAlumno(inputCi, estadoEl, 'error', validacionCi.error);
        return { valido: false, ci: null, idEstudiante: null };
    }

    const ciNumero = validacionCi.ciNumero;
    marcarEstadoCiAlumno(inputCi, estadoEl, 'pendiente', 'Verificando CI del estudiante...');

    try {
        const { data: estData, error: estError } = await supabaseClient
            .from('estudiante')
            .select('id, ci_persona')
            .eq('ci_persona', ciNumero)
            .maybeSingle();

        if (estError || !estData) {
            marcarEstadoCiAlumno(
                inputCi,
                estadoEl,
                'error',
                `No existe ningún estudiante registrado con el CI ${ciNumero}.`
            );
            return { valido: false, ci: ciNumero, idEstudiante: null };
        }

        const { data: perData } = await supabaseClient
            .from('persona')
            .select('nombres, apellidos')
            .eq('ci', ciNumero)
            .maybeSingle();

        const nombreAlumno = perData
            ? `${perData.nombres || ''} ${perData.apellidos || ''}`.trim()
            : '';

        marcarEstadoCiAlumno(
            inputCi,
            estadoEl,
            'ok',
            nombreAlumno
                ? `Estudiante verificado: ${nombreAlumno}`
                : `Estudiante verificado (CI ${ciNumero})`
        );

        return { valido: true, ci: ciNumero, idEstudiante: estData.id };
    } catch (err) {
        console.error('Error verificando CI de estudiante:', err);
        marcarEstadoCiAlumno(
            inputCi,
            estadoEl,
            'error',
            'Error al verificar el CI en Supabase.'
        );
        return { valido: false, ci: ciNumero, idEstudiante: null };
    }
}

function renderizarCamposHijos() {
    const cantidad = Number.parseInt(selectCantidadHijos.value, 10) || 0;
    contenedorHijos.innerHTML = '';

    for (let i = 1; i <= cantidad; i++) {
        const tarjeta = document.createElement('div');
        tarjeta.className = 'tarjeta-hijo';
        tarjeta.innerHTML = `
            <h3>Hijo / Estudiante ${i}</h3>
            <div class="grupo-input">
                <label for="ci-estudiante-${i}">CI del estudiante</label>
                <input type="text" id="ci-estudiante-${i}" name="ci_estudiante_${i}" placeholder="Ej. 8745123" required>
                <span id="estado-ci-${i}" class="estado-ci-alumno pendiente"></span>
            </div>
            <div class="grupo-input">
                <label for="relacion-estudiante-${i}">Relación con el estudiante</label>
                <input type="text" id="relacion-estudiante-${i}" name="relacion_estudiante_${i}" placeholder="Ej. Padre, Madre, Abuelo/a, Tutor legal" required>
            </div>
        `;
        contenedorHijos.appendChild(tarjeta);

        const inputCi = document.getElementById(`ci-estudiante-${i}`);
        let temporizador;

        inputCi.addEventListener('input', () => {
            clearTimeout(temporizador);
            if (!inputCi.value.trim()) {
                const estadoEl = document.getElementById(`estado-ci-${i}`);
                marcarEstadoCiAlumno(inputCi, estadoEl, 'pendiente', '');
                return;
            }
            temporizador = setTimeout(() => verificarCiEstudianteEnBD(i), 350);
        });

        inputCi.addEventListener('blur', () => {
            clearTimeout(temporizador);
            if (inputCi.value.trim()) {
                verificarCiEstudianteEnBD(i);
            }
        });
    }
}

selectCantidadHijos.addEventListener('change', renderizarCamposHijos);
renderizarCamposHijos();

// --- GUARDAR TUTOR Y RELACIONES EN SUPABASE ---
const formTutor = document.getElementById('formTutor');
const mensajeAlerta = document.getElementById('mensajeAlerta');
const btnGuardar = document.getElementById('btnGuardar');

function mostrarAlerta(texto, tipo) {
    mensajeAlerta.textContent = texto;
    mensajeAlerta.style.display = 'block';
    mensajeAlerta.className = tipo === 'error'
        ? 'mensaje-alerta alerta-error'
        : 'mensaje-alerta alerta-exito';
}

if (verificarSesionAdmin() && formTutor) {
    formTutor.addEventListener('submit', async function (event) {
        event.preventDefault();

        const ciRaw = document.getElementById('ci').value;
        const nombresRaw = document.getElementById('nombres').value;
        const apellidosRaw = document.getElementById('apellidos').value;
        const telefonoRaw = document.getElementById('telefono').value;
        const direccionRaw = document.getElementById('direccion').value;
        const correoRaw = document.getElementById('correo').value;
        const cantidadHijos = Number.parseInt(selectCantidadHijos.value, 10);

        mensajeAlerta.style.display = 'none';

        const validacionCi = validarCi(ciRaw, 'El CI del tutor');
        if (!validacionCi.valido) {
            mostrarAlerta(`No se pudo guardar al tutor: ${validacionCi.error}`, 'error');
            return;
        }

        const validacionNombres = validarNombrePersona(nombresRaw, 'Los nombres');
        if (!validacionNombres.valido) {
            mostrarAlerta(`No se pudo guardar al tutor: ${validacionNombres.error}`, 'error');
            return;
        }

        const validacionApellidos = validarNombrePersona(apellidosRaw, 'Los apellidos');
        if (!validacionApellidos.valido) {
            mostrarAlerta(`No se pudo guardar al tutor: ${validacionApellidos.error}`, 'error');
            return;
        }

        const validacionTelefono = validarTelefono(telefonoRaw);
        if (!validacionTelefono.valido) {
            mostrarAlerta(`No se pudo guardar al tutor: ${validacionTelefono.error}`, 'error');
            return;
        }

        const validacionDireccion = validarDireccion(direccionRaw);
        if (!validacionDireccion.valido) {
            mostrarAlerta(`No se pudo guardar al tutor: ${validacionDireccion.error}`, 'error');
            return;
        }

        const validacionCorreo = validarCorreo(correoRaw);
        if (!validacionCorreo.valido) {
            mostrarAlerta(`No se pudo guardar al tutor: ${validacionCorreo.error}`, 'error');
            return;
        }

        if (!Number.isInteger(cantidadHijos) || cantidadHijos < 0 || cantidadHijos > 5) {
            mostrarAlerta('No se pudo guardar al tutor: seleccione una cantidad de hijos válida.', 'error');
            return;
        }

        const ciNumero = validacionCi.ciNumero;
        const nombres = validacionNombres.valor;
        const apellidos = validacionApellidos.valor;
        const telefono = validacionTelefono.valor;
        const direccion = validacionDireccion.valor;
        const correo = validacionCorreo.valor;

        // Validar todos los hijos y verificar sus CIs en Supabase antes de guardar
        const hijos = [];
        const erroresHijos = [];
        const cisVistos = new Set();

        for (let i = 1; i <= cantidadHijos; i++) {
            const relacionRaw = document.getElementById(`relacion-estudiante-${i}`).value;
            const validacionRel = validarParentesco(relacionRaw);
            const verificacion = await verificarCiEstudianteEnBD(i);

            if (!verificacion.valido || !verificacion.idEstudiante) {
                erroresHijos.push(`Hijo/Estudiante ${i}: CI de estudiante inválido o no registrado.`);
            } else if (cisVistos.has(verificacion.ci)) {
                const inputCiEl = document.getElementById(`ci-estudiante-${i}`);
                const estadoEl = document.getElementById(`estado-ci-${i}`);
                marcarEstadoCiAlumno(inputCiEl, estadoEl, 'error', `El CI ${verificacion.ci} está repetido en otra casilla.`);
                erroresHijos.push(`Hijo/Estudiante ${i}: CI ${verificacion.ci} repetido.`);
            } else {
                cisVistos.add(verificacion.ci);
            }

            if (!validacionRel.valido) {
                erroresHijos.push(`Hijo/Estudiante ${i}: ${validacionRel.error}`);
            }

            if (verificacion.valido && verificacion.idEstudiante && validacionRel.valido) {
                hijos.push({
                    indice: i,
                    ciEstudiante: verificacion.ci,
                    idEstudiante: verificacion.idEstudiante,
                    relacionEstudiante: validacionRel.valor
                });
            }
        }

        if (erroresHijos.length > 0) {
            mostrarAlerta(`Revise los datos de los hijos: ${erroresHijos.join(' | ')}`, 'error');
            return;
        }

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

            // 2. Revisar si el tutor ya existe por ci_persona; si no, insertarlo y obtener su id
            const { data: tutorExistente, error: consultaTutorError } = await supabaseClient
                .from('tutor')
                .select('id, ci_persona')
                .eq('ci_persona', ciNumero)
                .maybeSingle();

            if (consultaTutorError) {
                console.error('Error consultando tutor:', consultaTutorError);
                mostrarAlerta(`Error al verificar tutor: ${consultaTutorError.message}`, 'error');
                return;
            }

            let idTutor = tutorExistente?.id ?? null;
            let tutorYaRegistrado = false;

            if (!tutorExistente) {
                const { data: tutorInsertado, error: tutorError } = await supabaseClient
                    .from('tutor')
                    .insert({
                        ci_persona: ciNumero
                    })
                    .select('id')
                    .single();

                if (tutorError || !tutorInsertado) {
                    console.error('Error guardando tutor:', tutorError);
                    mostrarAlerta(`Error al registrar tutor: ${tutorError?.message || 'No se obtuvo el ID del tutor.'}`, 'error');
                    return;
                }

                idTutor = tutorInsertado.id;
            } else {
                tutorYaRegistrado = true;
            }

            // 3. Crear usuario inicial solo si aún no tiene usuario registrado con ese CI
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
                        id_rol: ID_ROL_TUTOR
                    });

                if (usuarioError) {
                    console.error('Error creando usuario del tutor:', usuarioError);
                    if (usuarioError.code === '23505') {
                        mostrarAlerta('El tutor se registró, pero el correo electrónico ya está en uso.', 'error');
                    } else {
                        mostrarAlerta(`El tutor se registró, pero hubo un error con su usuario: ${usuarioError.message}`, 'error');
                    }
                    return;
                }
            }

            // 4. Asociar hijos/estudiantes en tutor_estudiante con id_tutor, id_estudiante y parentesco
            let relacionesNuevas = 0;

            for (const hijo of hijos) {
                const { data: relacionExistente } = await supabaseClient
                    .from('tutor_estudiante')
                    .select('id')
                    .eq('id_tutor', idTutor)
                    .eq('id_estudiante', hijo.idEstudiante)
                    .maybeSingle();

                if (!relacionExistente) {
                    const { error: relacionError } = await supabaseClient
                        .from('tutor_estudiante')
                        .insert({
                            id_tutor: idTutor,
                            id_estudiante: hijo.idEstudiante,
                            parentesco: hijo.relacionEstudiante
                        });

                    if (relacionError) {
                        console.error(`Error asociando hijo ${hijo.indice}:`, relacionError);
                        mostrarAlerta(`Error al asociar al estudiante CI ${hijo.ciEstudiante} en tutor_estudiante: ${relacionError.message}`, 'error');
                        return;
                    }
                    relacionesNuevas++;
                }
            }

            const mensajeFinal = tutorYaRegistrado
                ? `El tutor con CI ${ciNumero} ya estaba registrado (no se duplicó). Se agregaron ${relacionesNuevas} relación(es) nueva(s) en tutor_estudiante.`
                : `¡Tutor ${nombres} ${apellidos} (CI: ${ciNumero}) guardado correctamente (${relacionesNuevas} estudiante(s) asociado(s))! Contraseña inicial: ${ciNumero}`;

            mostrarAlerta(mensajeFinal, 'exito');
            formTutor.reset();
            renderizarCamposHijos();
        } catch (err) {
            console.error('Error inesperado al guardar tutor:', err);
            mostrarAlerta('Ocurrió un error al comunicarse con Supabase.', 'error');
        } finally {
            btnGuardar.disabled = false;
            btnGuardar.textContent = 'Guardar';
        }
    });
}