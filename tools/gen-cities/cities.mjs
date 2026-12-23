// Makes shell/services/cities.tsv, the places the weather can be of, from GeoNames'
// files (https://download.geonames.org/export/dump/, CC BY 4.0), in a folder:
//   cities15000.txt (out of its zip), admin1CodesASCII.txt, countryInfo.txt
// node tools/gen-cities/cities.mjs <folder>
// A line is: what the search looks in, name, where, latitude, longitude. The largest
// come first. The coordinates are to about a kilometre, which is enough for weather.
import fs from "node:fs";

const from = process.argv[2];
const read = name => fs.readFileSync(`${from}/${name}`, "utf8").split("\n").filter(l => l && !l.startsWith("#")).map(l => l.split("\t"));
const plain = text => text.normalize("NFD").replace(/\p{M}/gu, "").toLowerCase();

const states = Object.fromEntries(read("admin1CodesASCII.txt").map(([code, name]) => [code, name]));
const countries = Object.fromEntries(read("countryInfo.txt").map(c => [c[0], c[4]]));

const cities = read("cities15000.txt")
    .filter(c => c[7] !== "PPLX") // a part of a city
    .sort((a, b) => b[14] - a[14])
    .map(c => {
        const [, name, ascii, others, lat, lon] = c;
        // the other names, only of the large ones and in Latin letters: Lisboa, Muenchen
        const names = [name, ascii, ...(c[14] >= 300000 ? others.split(",").filter(n => /^[\p{Script=Latin}\p{M}' .-]+$/u.test(n) && !/^[A-Z]+$/.test(n)) : [])];
        const where = [states[`${c[8]}.${c[10]}`], countries[c[8]]].filter((w, i, all) => w && all.indexOf(w) === i && (i > 0 || w !== name)).join(", ");
        const keys = [...new Set(names.map(plain))];
        // one that starts like another is found by it already
        const short = keys.filter((k, i) => !keys.some((o, j) => j !== i && o.startsWith(k)));
        return [short.join(";"), name, where, Number(lat).toFixed(2), Number(lon).toFixed(2)].join("\t");
    });
fs.writeFileSync(new URL("../../shell/services/cities.tsv", import.meta.url), cities.join("\n") + "\n");
console.log(`${cities.length} places`);
