// Qué hace: pide a DeepSeek una segunda opinión sobre un cambio. Lee el cambio por la entrada
//           (git diff | node ...) y escribe la respuesta. No lee ni modifica archivos.
//           Es una ayuda para programar; la app no lo usa. Se paga por uso con la clave de cada uno,
//           que se lee de la variable de Windows DEEPSEEK_API_KEY y nunca se muestra.
// Lenguaje: JavaScript (Node 18 o más nuevo, sin paquetes).
import fs from 'node:fs';

const clave = (process.env.DEEPSEEK_API_KEY || '').trim();
if (!clave) {
  console.error('Falta la clave: define DEEPSEEK_API_KEY en Windows. Puedes seguir sin esta revisión.');
  process.exit(2);
}
const cambio = process.stdin.isTTY ? '' : fs.readFileSync(0, 'utf8');
if (!cambio.trim()) {
  console.error('No llegó ningún cambio. Uso: git diff | node .claude/scripts/deepseek-revisor.mjs "pregunta"');
  process.exit(2);
}
const prohibido = /key\.properties|\.env\b|BEGIN [A-Z ]*PRIVATE KEY|\bsk-[A-Za-z0-9]{16,}/;
if (cambio.split('\n').some((l) => /^(\+\+\+|---|[+-])/.test(l) && !l.includes('.gitignore') && prohibido.test(l))) {
  console.error('El cambio parece incluir una clave o un archivo privado. No se envió nada.');
  process.exit(3);
}
const pregunta = process.argv[2] || 'Busca fallos reales en este cambio.';
const respuesta = await fetch('https://api.deepseek.com/chat/completions', {
  method: 'POST',
  headers: { Authorization: `Bearer ${clave}`, 'Content-Type': 'application/json' },
  body: JSON.stringify({
    model: 'deepseek-flash',
    messages: [{
      role: 'user',
      content: `${cambio}\n\n${pregunta}\nEs una app Flutter de gastos personales. Señala solo fallos concretos ` +
        '(archivo, situación, consecuencia). Si no hay, dilo. Responde en español simple, máximo 250 palabras.',
    }],
  }),
});
if (!respuesta.ok) {
  console.error(`DeepSeek respondió con el error ${respuesta.status}.`);
  process.exit(1);
}
console.log((await respuesta.json()).choices[0].message.content);
