const PRESETS = {
    buggy: `// Problema: Encontrar dos números que sumen el objetivo (Two Sum)
// Fallo típico de IA: No valida entradas nulas y devuelve índices incorrectos si se repite el número
function solve(nums, target) {
    for (let i = 0; i < nums.length; i++) {
        let complement = target - nums[i];
        if (nums.includes(complement)) {
            return [i, nums.indexOf(complement)]; // Bug si complement === nums[i]
        }
    }
    return [];
}`,
    inefficient: `// Solución funcional pero con complejidad cuadrática O(n^2)
function solve(nums, target) {
    if (!Array.isArray(nums)) return [];
    for (let i = 0; i < nums.length; i++) {
        for (let j = i + 1; j < nums.length; j++) {
            if (nums[i] + nums[j] === target) {
                return [i, j];
            }
        }
    }
    return [];
}`,
    optimal: `// Solución óptima usando Hash Map en una sola pasada O(n)
function solve(nums, target) {
    if (!Array.isArray(nums)) return [];
    const seen = new Map();
    for (let i = 0; i < nums.length; i++) {
        const complement = target - nums[i];
        if (seen.has(complement)) {
            return [seen.get(complement), i];
        }
        seen.set(nums[i], i);
    }
    return [];
}`
};

const codeInput = document.getElementById('code-input');
const presetSelect = document.getElementById('preset-select');
const runBtn = document.getElementById('run-btn');
const execTimeEl = document.getElementById('exec-time');
const complexityEl = document.getElementById('complexity');
const testStatusEl = document.getElementById('test-status');
const feedbackList = document.getElementById('feedback-list');

// Cargar preset inicial
codeInput.value = PRESETS.buggy;

presetSelect.addEventListener('change', (e) => {
    codeInput.value = PRESETS[e.target.value];
});

runBtn.addEventListener('click', () => {
    const rawCode = codeInput.value;
    feedbackList.innerHTML = '';
    const findings = [];

    // 1. Análisis estático básico (Detección de patrones)
    const nestedLoops = (rawCode.match(/for\s*\(.*\{[\s\S]*for\s*\(/g) || []).length > 0;
    const usesMapOrSet = /new\s+(Map|Set)/.test(rawCode);
    const hasInputValidation = /Array\.isArray|!nums/.test(rawCode);
    const usesVar = /\bvar\b/.test(rawCode);

    if (usesVar) {
        findings.push({ type: 'warn', text: 'Uso de "var" detectado. Se recomienda "const" o "let" para evitar problemas de hoisting y scope.' });
    }
    if (!hasInputValidation) {
        findings.push({ type: 'warn', text: 'Falta validación de tipos en los parámetros de entrada (ej. Array.isArray).' });
    }
    if (nestedLoops) {
        complexityEl.textContent = 'O(n²)';
        complexityEl.style.color = 'var(--warning)';
        findings.push({ type: 'warn', text: 'Bucles anidados detectados: el rendimiento caerá con arrays grandes.' });
    } else if (usesMapOrSet) {
        complexityEl.textContent = 'O(n)';
        complexityEl.style.color = 'var(--success)';
        findings.push({ type: 'ok', text: 'Uso correcto de estructuras Hash (Map/Set) para búsqueda en tiempo constante.' });
    } else {
        complexityEl.textContent = 'O(n) / O(n²)';
        complexityEl.style.color = 'var(--text)';
    }

    // 2. Ejecución de batería de pruebas unitarias (Edge Cases)
    try {
        // Instanciamos la función de forma aislada
        const userFn = new Function(`${rawCode}; return solve;`)();

        const testCases = [
            { input: [[2, 7, 11, 15], 9], expected: [0, 1], desc: 'Caso estándar' },
            { input: [[3, 3], 6], expected: [0, 1], desc: 'Elementos duplicados (Edge Case)' },
            { input: [[3, 2, 4], 6], expected: [1, 2], desc: 'Evitar reutilizar el mismo índice' },
            { input: [[], 5], expected: [], desc: 'Array vacío' }
        ];

        let passed = 0;

        // Benchmark de rendimiento con array de 10,000 elementos
        const largeArray = Array.from({ length: 10000 }, (_, i) => i);
        const start = performance.now();
        userFn(largeArray, 19997);
        const end = performance.now();
        execTimeEl.textContent = `${(end - start).toFixed(2)} ms`;

        // Ejecutar tests funcionales
        for (const tc of testCases) {
            const result = userFn(...tc.input);
            const isMatch = JSON.stringify(result) === JSON.stringify(tc.expected);
            if (isMatch) {
                passed++;
            } else {
                findings.push({
                    type: 'error',
                    text: `Fallo en "${tc.desc}": esperado ${JSON.stringify(tc.expected)}, obtenido ${JSON.stringify(result)}.`
                });
            }
        }

        // Prueba de robustez con null
        try {
            userFn(null, 5);
        } catch (err) {
            findings.push({
                type: 'error',
                text: `Excepción no controlada al pasar "null": ${err.message}`
            });
        }

        testStatusEl.textContent = `${passed}/${testCases.length}`;
        testStatusEl.style.color = passed === testCases.length ? 'var(--success)' : 'var(--danger)';

        if (passed === testCases.length && findings.every(f => f.type === 'ok')) {
            findings.push({ type: 'ok', text: 'Todos los casos límite superados con éxito. Código apto para producción.' });
        }

    } catch (syntaxError) {
        testStatusEl.textContent = 'Error';
        testStatusEl.style.color = 'var(--danger)';
        execTimeEl.textContent = '-';
        findings.push({ type: 'error', text: `Error de sintaxis o ejecución: ${syntaxError.message}` });
    }

    // Renderizar resultados
    findings.forEach(item => {
        const li = document.createElement('li');
        li.className = item.type;
        li.textContent = item.text;
        feedbackList.appendChild(li);
    });
});