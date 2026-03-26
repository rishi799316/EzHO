const admin = require("firebase-admin");
const path = require("path");

const serviceAccountPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
if (!serviceAccountPath) {
  console.error("Missing GOOGLE_APPLICATION_CREDENTIALS. Set it to your service account JSON path.");
  process.exit(1);
}

const projectId = process.env.FIREBASE_PROJECT_ID || "hackathon-2026-edu";

admin.initializeApp({
  credential: admin.credential.cert(require(path.resolve(serviceAccountPath))),
  projectId,
});

const db = admin.firestore();

const subjects = [
  {
    id: "math",
    title: "Mathematics",
    levels: [
      { id: "math-1", title: "Warm Up", topic: "Number sense" },
      { id: "math-2", title: "Solve It", topic: "Equations" },
      { id: "math-3", title: "Speed Run", topic: "Trigonometry" },
      { id: "math-4", title: "Boss Round", topic: "Statistics" },
      { id: "math-5", title: "Mastery", topic: "Mixed challenge" },
    ],
  },
  {
    id: "science",
    title: "Science",
    levels: [
      { id: "science-1", title: "Warm Up", topic: "Motion" },
      { id: "science-2", title: "Solve It", topic: "Matter" },
      { id: "science-3", title: "Speed Run", topic: "Cells" },
      { id: "science-4", title: "Boss Round", topic: "Reactions" },
      { id: "science-5", title: "Mastery", topic: "Final challenge" },
    ],
  },
  {
    id: "social",
    title: "Social Studies",
    levels: [
      { id: "social-1", title: "Warm Up", topic: "History basics" },
      { id: "social-2", title: "Solve It", topic: "Civics" },
      { id: "social-3", title: "Speed Run", topic: "Geography" },
      { id: "social-4", title: "Boss Round", topic: "Nepal economy" },
      { id: "social-5", title: "Mastery", topic: "Map challenge" },
    ],
  },
  {
    id: "english",
    title: "English",
    levels: [
      { id: "english-1", title: "Warm Up", topic: "Vocabulary" },
      { id: "english-2", title: "Solve It", topic: "Grammar" },
      { id: "english-3", title: "Speed Run", topic: "Reading" },
      { id: "english-4", title: "Boss Round", topic: "Writing" },
      { id: "english-5", title: "Mastery", topic: "Literature" },
    ],
  },
  {
    id: "physics",
    title: "Physics",
    levels: [
      { id: "physics-1", title: "Warm Up", topic: "Motion" },
      { id: "physics-2", title: "Solve It", topic: "Forces" },
      { id: "physics-3", title: "Speed Run", topic: "Energy" },
      { id: "physics-4", title: "Boss Round", topic: "Waves" },
      { id: "physics-5", title: "Mastery", topic: "Electricity" },
    ],
  },
  {
    id: "chemistry",
    title: "Chemistry",
    levels: [
      { id: "chemistry-1", title: "Warm Up", topic: "Atoms" },
      { id: "chemistry-2", title: "Solve It", topic: "Bonding" },
      { id: "chemistry-3", title: "Speed Run", topic: "Reactions" },
      { id: "chemistry-4", title: "Boss Round", topic: "Organic chemistry" },
      { id: "chemistry-5", title: "Mastery", topic: "Solutions" },
    ],
  },
];

function topicIdFromTopic(topic) {
  return topic.trim().toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/(^-|-$)/g, "");
}

function makeQuestions(subjectId, levelId, topic, difficultyBase) {
  const levelNumber = parseInt(levelId.split("-")[1], 10) || difficultyBase;

  // Difficulty roughly follows node level: higher node → harder questions.
  const baseDifficulty = Math.min(5, Math.max(1, levelNumber));

  if (subjectId === "math") {
    return makeMathQuestions(levelId, topic, baseDifficulty);
  }
  if (subjectId === "science" || subjectId === "physics" || subjectId === "chemistry") {
    return makeScienceQuestions(subjectId, levelId, topic, baseDifficulty);
  }
  if (subjectId === "english") {
    return makeEnglishQuestions(levelId, topic, baseDifficulty);
  }
  if (subjectId === "social") {
    return makeSocialQuestions(levelId, topic, baseDifficulty);
  }

  // Fallback generic questions.
  return genericTopicQuestions(levelId, topic, baseDifficulty);
}

function genericTopicQuestions(levelId, topic, baseDifficulty) {
  const questions = [];
  for (let i = 1; i <= 5; i += 1) {
    questions.push({
      id: `${levelId}-q${i}`,
      prompt: `Which statement about ${topic} is most accurate?`,
      options: [
        `${topic} is important for this chapter.`,
        `${topic} is never used in real life.`,
        `${topic} only appears once in the course.`,
        `${topic} must always be memorized without understanding.`,
      ],
      answerIndex: 0,
      explanation: `We want learners to see ${topic} as an important idea that appears in many questions.`,
      topic,
      difficulty: baseDifficulty,
    });
  }
  return questions;
}

function makeMathQuestions(levelId, topic, baseDifficulty) {
  const questionsByLevel = {
    1: [
      {
        prompt: "What is 7 + 5?",
        options: ["10", "11", "12", "13"],
        answerIndex: 2,
        explanation: "7 + 5 = 12.",
      },
      {
        prompt: "Which number is even?",
        options: ["9", "11", "14", "21"],
        answerIndex: 2,
        explanation: "14 is the only even number.",
      },
      {
        prompt: "What is the value of 3 × 4?",
        options: ["7", "9", "11", "12"],
        answerIndex: 3,
        explanation: "3 × 4 = 12.",
      },
      {
        prompt: "Which is the smallest number?",
        options: ["8", "3", "5", "10"],
        answerIndex: 1,
        explanation: "3 is the smallest.",
      },
      {
        prompt: "What is 15 − 6?",
        options: ["9", "7", "6", "5"],
        answerIndex: 0,
        explanation: "15 − 6 = 9.",
      },
    ],
    2: [
      {
        prompt: "Solve for x: x + 4 = 9",
        options: ["3", "4", "5", "6"],
        answerIndex: 2,
        explanation: "x = 9 − 4 = 5.",
      },
      {
        prompt: "Solve for x: 3x = 18",
        options: ["4", "5", "6", "9"],
        answerIndex: 2,
        explanation: "x = 18 ÷ 3 = 6.",
      },
      {
        prompt: "Which equation is true?",
        options: ["5 + 5 = 11", "7 + 2 = 9", "6 + 4 = 15", "8 + 3 = 12"],
        answerIndex: 1,
        explanation: "7 + 2 = 9 is correct.",
      },
      {
        prompt: "Solve for x: x − 3 = 2",
        options: ["3", "4", "5", "6"],
        answerIndex: 2,
        explanation: "x = 2 + 3 = 5.",
      },
      {
        prompt: "What is 2x when x = 7?",
        options: ["9", "11", "12", "14"],
        answerIndex: 3,
        explanation: "2 × 7 = 14.",
      },
    ],
    3: [
      {
        prompt: "In a right triangle, which ratio represents sin(θ)?",
        options: ["Adjacent/Hypotenuse", "Opposite/Hypotenuse", "Opposite/Adjacent", "Hypotenuse/Opposite"],
        answerIndex: 1,
        explanation: "sin(θ) = opposite ÷ hypotenuse.",
      },
      {
        prompt: "If sin(30°) = 1/2, what is cos(60°)?",
        options: ["1/4", "1/2", "√3/2", "1"],
        answerIndex: 1,
        explanation: "cos(60°) = 1/2.",
      },
      {
        prompt: "In a right triangle, which function uses adjacent and hypotenuse?",
        options: ["sin", "cos", "tan", "cot"],
        answerIndex: 1,
        explanation: "cos(θ) = adjacent ÷ hypotenuse.",
      },
      {
        prompt: "If tan(θ) = opposite/adjacent, then tan(45°) is:",
        options: ["0", "1", "√2", "2"],
        answerIndex: 1,
        explanation: "tan(45°) = 1.",
      },
      {
        prompt: "Which identity is correct?",
        options: ["sin²θ + cos²θ = 1", "sin²θ − cos²θ = 1", "sinθ + cosθ = 1", "tanθ · cotθ = 0"],
        answerIndex: 0,
        explanation: "The Pythagorean identity is sin²θ + cos²θ = 1.",
      },
    ],
    4: [
      {
        prompt: "The mean of 2, 4, 6, 8 is:",
        options: ["4", "5", "6", "7"],
        answerIndex: 1,
        explanation: "(2 + 4 + 6 + 8) ÷ 4 = 5.",
      },
      {
        prompt: "The median of 3, 7, 9, 11, 13 is:",
        options: ["7", "9", "11", "13"],
        answerIndex: 1,
        explanation: "The middle value is 9.",
      },
      {
        prompt: "The mode of 2, 2, 3, 4, 4, 4 is:",
        options: ["2", "3", "4", "No mode"],
        answerIndex: 2,
        explanation: "4 appears most often.",
      },
      {
        prompt: "If the range of a data set is 12 and the smallest value is 5, the largest value is:",
        options: ["12", "15", "17", "19"],
        answerIndex: 3,
        explanation: "5 + 12 = 17 (check options)",
      },
      {
        prompt: "Which measure is most affected by an extreme value (outlier)?",
        options: ["Mean", "Median", "Mode", "Range"],
        answerIndex: 0,
        explanation: "The mean is pulled in the direction of an outlier.",
      },
    ],
    5: [
      {
        prompt: "Which of the following is a prime number?",
        options: ["21", "29", "35", "39"],
        answerIndex: 1,
        explanation: "29 is prime.",
      },
      {
        prompt: "What is 40% of 50?",
        options: ["10", "15", "20", "25"],
        answerIndex: 2,
        explanation: "0.4 × 50 = 20.",
      },
      {
        prompt: "Simplify: (3x + 2x)",
        options: ["5x", "6x", "x^2", "x"],
        answerIndex: 0,
        explanation: "3x + 2x = 5x.",
      },
      {
        prompt: "If a square has side 6 cm, its area is:",
        options: ["12 cm²", "18 cm²", "24 cm²", "36 cm²"],
        answerIndex: 3,
        explanation: "Area = 6 × 6 = 36 cm².",
      },
      {
        prompt: "The probability of getting heads in one fair coin toss is:",
        options: ["0", "1/2", "1", "2"],
        answerIndex: 1,
        explanation: "There are two equally likely outcomes: heads or tails.",
      },
    ],
  };

  const levelNumber = Math.min(5, Math.max(1, parseInt(levelId.split("-")[1], 10) || 1));
  const chosen = questionsByLevel[levelNumber] || questionsByLevel[1];

  return chosen.map((q, index) => ({
    id: `${levelId}-q${index + 1}`,
    prompt: q.prompt,
    options: q.options,
    answerIndex: q.answerIndex,
    explanation: q.explanation,
    topic,
    difficulty: baseDifficulty,
  }));
}

function makeScienceQuestions(subjectId, levelId, topic, baseDifficulty) {
  const levelNumber = Math.min(5, Math.max(1, parseInt(levelId.split("-")[1], 10) || 1));

  const scienceLevels = {
    1: [
      {
        prompt: "Which quantity tells us how fast something moves?",
        options: ["Mass", "Speed", "Temperature", "Volume"],
        answerIndex: 1,
        explanation: "Speed measures how fast an object moves.",
      },
      {
        prompt: "Which of these is a force?",
        options: ["Push", "Heat", "Light", "Sound"],
        answerIndex: 0,
        explanation: "A push or pull is a force.",
      },
      {
        prompt: "What happens to speed if distance is fixed but time decreases?",
        options: ["Speed decreases", "Speed stays same", "Speed increases", "Speed becomes zero"],
        answerIndex: 2,
        explanation: "Less time for same distance means greater speed.",
      },
      {
        prompt: "Which surface gives least friction?",
        options: ["Rough road", "Ice", "Sand", "Carpet"],
        answerIndex: 1,
        explanation: "Ice is very smooth so friction is low.",
      },
      {
        prompt: "Which device is used to measure time in experiments?",
        options: ["Meter scale", "Clock/stopwatch", "Spring", "Magnet"],
        answerIndex: 1,
        explanation: "A clock or stopwatch measures time.",
      },
    ],
    2: [
      {
        prompt: "Matter is anything that:",
        options: ["Has mass and occupies space", "Has only mass", "Has only volume", "Is invisible"],
        answerIndex: 0,
        explanation: "Matter has both mass and volume.",
      },
      {
        prompt: "Which state of matter has a fixed volume but no fixed shape?",
        options: ["Solid", "Liquid", "Gas", "Plasma"],
        answerIndex: 1,
        explanation: "Liquids take the shape of container but volume stays same.",
      },
      {
        prompt: "Ice changing to water is an example of:",
        options: ["Freezing", "Melting", "Evaporation", "Condensation"],
        answerIndex: 1,
        explanation: "Solid to liquid is melting.",
      },
      {
        prompt: "Which process turns water into water vapour?",
        options: ["Melting", "Evaporation", "Freezing", "Condensation"],
        answerIndex: 1,
        explanation: "Evaporation changes liquid water to vapour.",
      },
      {
        prompt: "Particles in a solid are:",
        options: ["Far apart", "Very close and fixed", "Random and far", "Not moving at all"],
        answerIndex: 1,
        explanation: "Particles in a solid are tightly packed in fixed positions.",
      },
    ],
    3: [
      {
        prompt: "The basic unit of life is:",
        options: ["Tissue", "Organ", "Cell", "Organ system"],
        answerIndex: 2,
        explanation: "Cell is the structural and functional unit of life.",
      },
      {
        prompt: "Which cell part controls all activities?",
        options: ["Cytoplasm", "Nucleus", "Cell membrane", "Vacuole"],
        answerIndex: 1,
        explanation: "The nucleus is the control centre of the cell.",
      },
      {
        prompt: "Which structure is present only in plant cells?",
        options: ["Cell wall", "Nucleus", "Cytoplasm", "Mitochondria"],
        answerIndex: 0,
        explanation: "Plant cells have a rigid cell wall.",
      },
      {
        prompt: "Which organelle is called the powerhouse of the cell?",
        options: ["Nucleus", "Mitochondria", "Ribosome", "Golgi body"],
        answerIndex: 1,
        explanation: "Mitochondria release energy during respiration.",
      },
      {
        prompt: "Which part of the cell makes proteins?",
        options: ["Ribosomes", "Vacuole", "Cell wall", "Chloroplast"],
        answerIndex: 0,
        explanation: "Ribosomes are the site of protein synthesis.",
      },
    ],
    4: [
      {
        prompt: "A chemical reaction that releases heat is called:",
        options: ["Endothermic", "Exothermic", "Neutral", "Physical"],
        answerIndex: 1,
        explanation: "Exothermic reactions release heat to surroundings.",
      },
      {
        prompt: "Which observation shows a chemical change?",
        options: ["Ice melting", "Water boiling", "Iron rusting", "Water freezing"],
        answerIndex: 2,
        explanation: "Rusting forms a new substance (iron oxide).",
      },
      {
        prompt: "Which of these is a sign of a chemical reaction?",
        options: ["Change of state only", "Colour change", "Breaking a glass", "Cutting paper"],
        answerIndex: 1,
        explanation: "Colour change often indicates a new substance formed.",
      },
      {
        prompt: "Burning of paper is:",
        options: ["Physical change", "Chemical change", "Reversible", "No change"],
        answerIndex: 1,
        explanation: "Burning forms ash and gas, so it is chemical.",
      },
      {
        prompt: "Which reaction type has two compounds exchanging ions?",
        options: ["Combination", "Decomposition", "Double displacement", "Neutralization"],
        answerIndex: 2,
        explanation: "Double displacement involves exchange of ions.",
      },
    ],
    5: [
      {
        prompt: "Which is NOT a renewable energy source?",
        options: ["Wind", "Solar", "Coal", "Hydro"],
        answerIndex: 2,
        explanation: "Coal is a fossil fuel and non‑renewable.",
      },
      {
        prompt: "Which layer of the atmosphere protects us from UV rays?",
        options: ["Troposphere", "Stratosphere (ozone)", "Mesosphere", "Thermosphere"],
        answerIndex: 1,
        explanation: "Ozone in the stratosphere absorbs harmful UV.",
      },
      {
        prompt: "Which gas is most responsible for global warming?",
        options: ["Oxygen", "Nitrogen", "Carbon dioxide", "Neon"],
        answerIndex: 2,
        explanation: "CO₂ is a major greenhouse gas.",
      },
      {
        prompt: "Planting more trees mainly helps by:",
        options: ["Increasing smoke", "Reducing CO₂", "Adding plastic", "Wasting water"],
        answerIndex: 1,
        explanation: "Trees absorb CO₂ during photosynthesis.",
      },
      {
        prompt: "Which step should we follow for waste management?",
        options: ["Burn all waste", "Dump in river", "Reduce, reuse, recycle", "Throw anywhere"],
        answerIndex: 2,
        explanation: "Reduce, reuse, recycle is the correct approach.",
      },
    ],
  };

  const physicsLevels = {
    1: [
      {
        prompt: "Which quantity is measured in meters (m)?",
        options: ["Time", "Mass", "Length", "Temperature"],
        answerIndex: 2,
        explanation: "SI unit of length is metre.",
      },
      {
        prompt: "Which instrument measures electric current?",
        options: ["Voltmeter", "Ammeter", "Thermometer", "Stopwatch"],
        answerIndex: 1,
        explanation: "Ammeter measures current.",
      },
      {
        prompt: "Which unit is used for force?",
        options: ["Joule", "Newton", "Watt", "Pascal"],
        answerIndex: 1,
        explanation: "The SI unit of force is newton (N).",
      },
      {
        prompt: "Distance divided by time gives:",
        options: ["Power", "Speed", "Energy", "Force"],
        answerIndex: 1,
        explanation: "Speed = distance / time.",
      },
      {
        prompt: "Which graph shows uniform speed?",
        options: ["Curved distance‑time", "Straight line distance‑time", "Horizontal time axis", "Random points"],
        answerIndex: 1,
        explanation: "Uniform speed gives a straight line in distance‑time graph.",
      },
    ],
    2: [
      {
        prompt: "Which law states that an object remains at rest or in uniform motion unless acted by a force?",
        options: ["Newton's first law", "Second law", "Third law", "Law of gravitation"],
        answerIndex: 0,
        explanation: "First law is law of inertia.",
      },
      {
        prompt: "Action and reaction forces are:",
        options: ["Equal and same direction", "Equal and opposite", "Unequal and same direction", "Unequal and opposite"],
        answerIndex: 1,
        explanation: "Newton's third law: equal in magnitude, opposite in direction.",
      },
      {
        prompt: "Weight of an object is:",
        options: ["Mass × gravity", "Mass / gravity", "Volume × gravity", "Constant everywhere"],
        answerIndex: 0,
        explanation: "Weight = m × g.",
      },
      {
        prompt: "If net force on a body is zero, its motion is:",
        options: ["Accelerated", "Uniform or at rest", "Circular", "Vibratory"],
        answerIndex: 1,
        explanation: "Zero net force → no acceleration.",
      },
      {
        prompt: "Momentum equals:",
        options: ["Force × time", "Mass × velocity", "Power × time", "Mass × acceleration"],
        answerIndex: 1,
        explanation: "p = m × v.",
      },
    ],
    3: [
      {
        prompt: "Energy stored in a stretched spring is:",
        options: ["Kinetic", "Potential", "Chemical", "Thermal"],
        answerIndex: 1,
        explanation: "It is elastic potential energy.",
      },
      {
        prompt: "SI unit of work is:",
        options: ["Watt", "Joule", "Newton", "Pascal"],
        answerIndex: 1,
        explanation: "Work and energy both in joules.",
      },
      {
        prompt: "Power is defined as:",
        options: ["Work × time", "Work/time", "Force × distance", "Energy × mass"],
        answerIndex: 1,
        explanation: "Power = work done per unit time.",
      },
      {
        prompt: "Kinetic energy depends on:",
        options: ["Only mass", "Only speed", "Both mass and speed", "Only height"],
        answerIndex: 2,
        explanation: "KE = 1/2 m v².",
      },
      {
        prompt: "Which of these is not a renewable energy source?",
        options: ["Solar", "Wind", "Hydro", "Coal"],
        answerIndex: 3,
        explanation: "Coal is non‑renewable.",
      },
    ],
    4: [
      {
        prompt: "In a transverse wave, particles of the medium vibrate:",
        options: ["Along direction of wave", "Perpendicular to direction", "Randomly", "Not at all"],
        answerIndex: 1,
        explanation: "Transverse: vibration ⟂ direction of propagation.",
      },
      {
        prompt: "Frequency is measured in:",
        options: ["Hertz", "Joule", "Newton", "Meter"],
        answerIndex: 0,
        explanation: "Hz is cycles per second.",
      },
      {
        prompt: "Speed of a wave equals:",
        options: ["Wavelength × frequency", "Wavelength / frequency", "Amplitude × time", "Frequency / amplitude"],
        answerIndex: 0,
        explanation: "v = λ × f.",
      },
      {
        prompt: "Echo is heard when sound:",
        options: ["Is absorbed", "Is refracted", "Is reflected", "Stops"],
        answerIndex: 2,
        explanation: "Echo is due to reflection of sound.",
      },
      {
        prompt: "Ultrasonic waves have frequency:",
        options: ["Less than 20 Hz", "20–20,000 Hz", "More than 20,000 Hz", "Zero"],
        answerIndex: 2,
        explanation: "Above audible range of humans.",
      },
    ],
    5: [
      {
        prompt: "Which charge do electrons carry?",
        options: ["Positive", "Negative", "Neutral", "Both"],
        answerIndex: 1,
        explanation: "Electrons are negatively charged.",
      },
      {
        prompt: "SI unit of electric current is:",
        options: ["Volt", "Ohm", "Ampere", "Coulomb"],
        answerIndex: 2,
        explanation: "Current is measured in ampere.",
      },
      {
        prompt: "Ohm's law relates voltage, current and:",
        options: ["Power", "Energy", "Resistance", "Charge"],
        answerIndex: 2,
        explanation: "V = I × R.",
      },
      {
        prompt: "Which material is a good conductor?",
        options: ["Rubber", "Glass", "Copper", "Plastic"],
        answerIndex: 2,
        explanation: "Copper allows current easily.",
      },
      {
        prompt: "The device that converts electrical energy into light is:",
        options: ["Motor", "Bulb", "Battery", "Switch"],
        answerIndex: 1,
        explanation: "Bulb glows using electric energy.",
      },
    ],
  };

  const chemistryLevels = {
    1: [
      {
        prompt: "The smallest particle of an element is called:",
        options: ["Molecule", "Atom", "Ion", "Compound"],
        answerIndex: 1,
        explanation: "Atom is the smallest unit of an element.",
      },
      {
        prompt: "Which sub‑atomic particle has a positive charge?",
        options: ["Electron", "Proton", "Neutron", "Photon"],
        answerIndex: 1,
        explanation: "Protons are positively charged.",
      },
      {
        prompt: "Electrons revolve around the nucleus in:",
        options: ["Shells", "Nucleus", "Protons", "Neutrons"],
        answerIndex: 0,
        explanation: "Electrons occupy shells/energy levels.",
      },
      {
        prompt: "Which is a noble gas?",
        options: ["Oxygen", "Nitrogen", "Neon", "Hydrogen"],
        answerIndex: 2,
        explanation: "Neon is an inert gas.",
      },
      {
        prompt: "Chemical symbol of sodium is:",
        options: ["S", "Na", "Sn", "Si"],
        answerIndex: 1,
        explanation: "Sodium is Na.",
      },
    ],
    2: [
      {
        prompt: "A bond formed by sharing electrons is:",
        options: ["Ionic", "Metallic", "Covalent", "Hydrogen"],
        answerIndex: 2,
        explanation: "Covalent bonds involve sharing of electrons.",
      },
      {
        prompt: "NaCl is an example of:",
        options: ["Covalent compound", "Ionic compound", "Metal", "Non‑metal"],
        answerIndex: 1,
        explanation: "Sodium chloride is ionic.",
      },
      {
        prompt: "Which particle is gained or lost in ion formation?",
        options: ["Neutron", "Proton", "Electron", "Nucleus"],
        answerIndex: 2,
        explanation: "Ions form by gain or loss of electrons.",
      },
      {
        prompt: "Which bond is strongest among these?",
        options: ["Hydrogen", "Metallic", "Ionic", "Covalent (multiple)"],
        answerIndex: 3,
        explanation: "Multiple covalent bonds can be very strong.",
      },
      {
        prompt: "Water is a:",
        options: ["Element", "Mixture", "Compound", "Ion"],
        answerIndex: 2,
        explanation: "H₂O is a compound.",
      },
    ],
    3: [
      {
        prompt: "Which reaction type has one reactant forming two or more products?",
        options: ["Combination", "Decomposition", "Displacement", "Neutralization"],
        answerIndex: 1,
        explanation: "Decomposition breaks one substance into many.",
      },
      {
        prompt: "Burning of magnesium ribbon in air is:",
        options: ["Combination", "Decomposition", "Double displacement", "Neutralization"],
        answerIndex: 0,
        explanation: "Mg combines with oxygen → MgO.",
      },
      {
        prompt: "Which reaction is neutralization?",
        options: ["Acid + base → salt + water", "Metal + acid", "Salt + water", "Gas + solid"],
        answerIndex: 0,
        explanation: "Neutralization forms salt and water.",
      },
      {
        prompt: "Rusting of iron requires:",
        options: ["Iron and water only", "Iron and oxygen only", "Iron, water and oxygen", "Iron and nitrogen"],
        answerIndex: 2,
        explanation: "Moist air (water + oxygen) causes rust.",
      },
      {
        prompt: "A chemical equation is balanced to obey:",
        options: ["Law of volume", "Law of energy", "Law of mass conservation", "Law of speed"],
        answerIndex: 2,
        explanation: "Total mass of reactants = products.",
      },
    ],
    4: [
      {
        prompt: "The simplest organic compounds are:",
        options: ["Alcohols", "Alkanes", "Acids", "Esters"],
        answerIndex: 1,
        explanation: "Alkanes are simplest hydrocarbons.",
      },
      {
        prompt: "The functional group –OH represents:",
        options: ["Acid", "Alcohol", "Aldehyde", "Ketone"],
        answerIndex: 1,
        explanation: "–OH is alcohol group.",
      },
      {
        prompt: "Which compound is an organic acid?",
        options: ["CH₃COOH", "NaCl", "H₂", "O₂"],
        answerIndex: 0,
        explanation: "Ethanoic acid is an organic acid.",
      },
      {
        prompt: "Soap is formed from fats and:",
        options: ["Acid", "Base", "Salt", "Water only"],
        answerIndex: 1,
        explanation: "Saponification uses a strong base.",
      },
      {
        prompt: "Which of these is a hydrocarbon?",
        options: ["CO₂", "H₂O", "CH₄", "NaOH"],
        answerIndex: 2,
        explanation: "Methane (CH₄) contains only C and H.",
      },
    ],
    5: [
      {
        prompt: "A solution that resists change in pH is called:",
        options: ["Salt", "Indicator", "Buffer", "Acid"],
        answerIndex: 2,
        explanation: "Buffers resist pH change.",
      },
      {
        prompt: "pH less than 7 represents:",
        options: ["Neutral", "Acidic", "Basic", "No solution"],
        answerIndex: 1,
        explanation: "Acids have pH < 7.",
      },
      {
        prompt: "Which is most basic?",
        options: ["pH 6", "pH 7", "pH 8", "pH 3"],
        answerIndex: 2,
        explanation: "Higher pH above 7 is more basic.",
      },
      {
        prompt: "Solubility of a solid in water usually:",
        options: ["Decreases with temperature", "Increases with temperature", "Never changes", "Becomes zero"],
        answerIndex: 1,
        explanation: "Most solids dissolve more at higher temperature.",
      },
      {
        prompt: "Which of these is an electrolyte?",
        options: ["Sugar solution", "Distilled water", "Salt solution", "Oil"],
        answerIndex: 2,
        explanation: "Salt solution conducts electricity.",
      },
    ],
  };

  let bank;
  if (subjectId === "science") {
    bank = scienceLevels[levelNumber];
  } else if (subjectId === "physics") {
    bank = physicsLevels[levelNumber];
  } else if (subjectId === "chemistry") {
    bank = chemistryLevels[levelNumber];
  }

  const chosen = bank && bank.length ? bank : scienceLevels[levelNumber] || scienceLevels[1];

  return chosen.map((q, index) => ({
    id: `${levelId}-q${index + 1}`,
    prompt: q.prompt,
    options: q.options,
    answerIndex: q.answerIndex,
    explanation: q.explanation,
    topic,
    difficulty: baseDifficulty,
  }));
}

function makeEnglishQuestions(levelId, topic, baseDifficulty) {
  const levelNumber = Math.min(5, Math.max(1, parseInt(levelId.split("-")[1], 10) || 1));

  const englishLevels = {
    1: [
      {
        prompt: "Which word is a noun?",
        options: ["Run", "Quickly", "Happiness", "Blue"],
        answerIndex: 2,
        explanation: "'Happiness' is a naming word (noun).",
      },
      {
        prompt: "Choose the correct article: 'I saw ____ elephant.'",
        options: ["a", "an", "the", "no article"],
        answerIndex: 1,
        explanation: "Use 'an' before a vowel sound.",
      },
      {
        prompt: "Which is a describing word (adjective)?",
        options: ["Slowly", "Green", "Quickly", "Write"],
        answerIndex: 1,
        explanation: "'Green' describes a noun.",
      },
      {
        prompt: "Which sentence is punctuated correctly?",
        options: [
          "what time is it?",
          "What time is it.",
          "What time is it?",
          "what time is it.",
        ],
        answerIndex: 2,
        explanation: "Capital letter at start and question mark at end.",
      },
      {
        prompt: "Choose the plural of 'child'.",
        options: ["childs", "childes", "children", "child"],
        answerIndex: 2,
        explanation: "Irregular plural of child is children.",
      },
    ],
    2: [
      {
        prompt: "Choose the correct past tense: 'Yesterday, I ____ to school.'",
        options: ["go", "went", "going", "gone"],
        answerIndex: 1,
        explanation: "'Went' is the simple past form of go.",
      },
      {
        prompt: "Which word is a synonym of 'big'?",
        options: ["Tiny", "Huge", "Narrow", "Short"],
        answerIndex: 1,
        explanation: "'Huge' has a similar meaning.",
      },
      {
        prompt: "Choose the correct comparative form: 'This box is ____ than that one.'",
        options: ["heavy", "heavier", "heaviest", "more heavy"],
        answerIndex: 1,
        explanation: "Comparative of heavy is heavier.",
      },
      {
        prompt: "Which sentence uses a preposition correctly?",
        options: [
          "She sat on the chair.",
          "She sat in the top.",
          "She sat under the on table.",
          "She sat over in chair.",
        ],
        answerIndex: 0,
        explanation: "'On the chair' is correct.",
      },
      {
        prompt: "Which sentence is in present continuous tense?",
        options: [
          "She reads a book.",
          "She is reading a book.",
          "She will read a book.",
          "She read a book.",
        ],
        answerIndex: 1,
        explanation: "'Is reading' shows an action happening now.",
      },
    ],
    3: [
      {
        prompt: "Identify the main clause: 'When it rains, I stay inside.'",
        options: ["When it rains", "I stay inside", "When it", "Rains"],
        answerIndex: 1,
        explanation: "'I stay inside' can stand alone as a sentence.",
      },
      {
        prompt: "Choose the correct reported speech: He said, 'I am tired.'",
        options: [
          "He said that he is tired.",
          "He said that he was tired.",
          "He says he was tired.",
          "He told that he tired.",
        ],
        answerIndex: 1,
        explanation: "Tense usually shifts one step back in reported speech.",
      },
      {
        prompt: "Which sentence uses the comma correctly?",
        options: [
          "Before eating let us wash our hands.",
          "Before eating, let us wash our hands.",
          "Before, eating let us wash our hands.",
          "Before eating let, us wash our hands.",
        ],
        answerIndex: 1,
        explanation: "Comma comes after the introductory phrase.",
      },
      {
        prompt: "Which is a metaphor?",
        options: [
          "As brave as a lion.",
          "He is a shining star.",
          "He runs like the wind.",
          "He is brave.",
        ],
        answerIndex: 1,
        explanation: "Comparing directly without 'like' or 'as'.",
      },
      {
        prompt: "Which sentence is in passive voice?",
        options: [
          "The teacher praised the student.",
          "The student praised the teacher.",
          "The student was praised by the teacher.",
          "The teacher was praising the student.",
        ],
        answerIndex: 2,
        explanation: "Subject receives the action in passive voice.",
      },
    ],
    4: [
      {
        prompt: "Which sentence is free of grammatical error?",
        options: [
          "She don't like apples.",
          "She doesn't likes apples.",
          "She doesn't like apples.",
          "She not like apples.",
        ],
        answerIndex: 2,
        explanation: "Subject‑verb agreement is correct here.",
      },
      {
        prompt: "Choose the correct conditional: If it ____ tomorrow, we will stay home.",
        options: ["rains", "rained", "will rain", "rain"],
        answerIndex: 0,
        explanation: "First conditional uses present simple after 'if'.",
      },
      {
        prompt: "Which option best replaces the underlined part? 'He completed the work in a short period of time.'",
        options: ["quickly", "at fast", "with hurry", "in quick"],
        answerIndex: 0,
        explanation: "'Quickly' is concise and natural.",
      },
      {
        prompt: "Identify the type of sentence: 'Please close the door.'",
        options: ["Declarative", "Imperative", "Interrogative", "Exclamatory"],
        answerIndex: 1,
        explanation: "It expresses a command/request.",
      },
      {
        prompt: "Which word is an antonym of 'scarce'?",
        options: ["Rare", "Few", "Plentiful", "Limited"],
        answerIndex: 2,
        explanation: "'Plentiful' is opposite of scarce.",
      },
    ],
    5: [
      {
        prompt: "Choose the best thesis statement for an essay on reading.",
        options: [
          "Reading is fun.",
          "Reading every day improves vocabulary, focus, and imagination.",
          "Books are everywhere.",
          "Some people read novels.",
        ],
        answerIndex: 1,
        explanation: "It states a clear main idea with reasons.",
      },
      {
        prompt: "Which sentence has correct parallel structure?",
        options: [
          "She likes reading, to swim, and jogging.",
          "She likes reading, swimming, and jogging.",
          "She likes to read, swimming, and jog.",
          "She likes to reading, swim, and jog.",
        ],
        answerIndex: 1,
        explanation: "All items use the -ing form.",
      },
      {
        prompt: "What is the tone of the sentence: 'The results were truly disappointing.'",
        options: ["Joyful", "Sarcastic", "Disappointed", "Excited"],
        answerIndex: 2,
        explanation: "Speaker clearly feels disappointed.",
      },
      {
        prompt: "Which word best completes: 'The scientist presented a very ____ explanation.'",
        options: ["colorful", "confusing", "clear", "noisy"],
        answerIndex: 2,
        explanation: "'Clear' makes the sentence positive and logical.",
      },
      {
        prompt: "Which of these is an example of bias in writing?",
        options: [
          "Giving facts from both sides.",
          "Using neutral language.",
          "Using only positive words for one side.",
          "Explaining data clearly.",
        ],
        answerIndex: 2,
        explanation: "Biased writing favours one side strongly.",
      },
    ],
  };

  const chosen = englishLevels[levelNumber] || englishLevels[1];

  return chosen.map((q, index) => ({
    id: `${levelId}-q${index + 1}`,
    prompt: q.prompt,
    options: q.options,
    answerIndex: q.answerIndex,
    explanation: q.explanation,
    topic,
    difficulty: baseDifficulty,
  }));
}

function makeSocialQuestions(levelId, topic, baseDifficulty) {
  const levelNumber = Math.min(5, Math.max(1, parseInt(levelId.split("-")[1], 10) || 1));

  const socialLevels = {
    1: [
      {
        prompt: "Which of these is a democratic action?",
        options: ["One person rules forever", "Citizens vote in elections", "Only one party is allowed", "People have no rights"],
        answerIndex: 1,
        explanation: "Voting in elections is a key part of democracy.",
      },
      {
        prompt: "What does a constitution do?",
        options: ["Decides weather", "Sets basic rules of a country", "Controls shops", "Makes food"],
        answerIndex: 1,
        explanation: "Constitution lays down fundamental laws.",
      },
      {
        prompt: "Which of these is a fundamental right?",
        options: ["Right to watch TV", "Right to equality", "Right to gossip", "Right to play cards"],
        answerIndex: 1,
        explanation: "Right to equality is a fundamental right.",
      },
      {
        prompt: "Who heads a local municipality?",
        options: ["President", "Mayor/Chairperson", "Governor", "Judge"],
        answerIndex: 1,
        explanation: "Mayor or chairperson leads local bodies.",
      },
      {
        prompt: "Citizens show responsibility by:",
        options: ["Breaking rules", "Paying taxes", "Damaging property", "Ignoring others"],
        answerIndex: 1,
        explanation: "Paying taxes helps the state run services.",
      },
    ],
    2: [
      {
        prompt: "A map mainly shows:",
        options: ["Movies", "Stories", "Places", "Songs"],
        answerIndex: 2,
        explanation: "Maps show the locations of places.",
      },
      {
        prompt: "On most maps, the top side usually points to:",
        options: ["East", "West", "North", "South"],
        answerIndex: 2,
        explanation: "Standard maps have north at the top.",
      },
      {
        prompt: "Which direction is opposite to east?",
        options: ["West", "North", "South", "North‑east"],
        answerIndex: 0,
        explanation: "East and west are opposite.",
      },
      {
        prompt: "A globe is a model of:",
        options: ["The Sun", "The Earth", "The Moon", "The Ocean"],
        answerIndex: 1,
        explanation: "Globe represents the Earth.",
      },
      {
        prompt: "Which feature shows height on a physical map?",
        options: ["Colours and contour lines", "Only symbols", "Photographs", "Stories"],
        answerIndex: 0,
        explanation: "Physical maps use colours/contours for height.",
      },
    ],
    3: [
      {
        prompt: "Which is an example of a community helper?",
        options: ["Teacher", "Rock", "Mountain", "River"],
        answerIndex: 0,
        explanation: "Teachers help the community by educating children.",
      },
      {
        prompt: "A farmer mainly helps the community by:",
        options: ["Teaching", "Growing food", "Policing", "Judging"],
        answerIndex: 1,
        explanation: "Farmers produce food.",
      },
      {
        prompt: "Which place provides health services?",
        options: ["School", "Hospital", "Court", "Market"],
        answerIndex: 1,
        explanation: "Hospitals treat sick people.",
      },
      {
        prompt: "A good neighbour should:",
        options: ["Create noise", "Help and respect others", "Fight often", "Ignore everyone"],
        answerIndex: 1,
        explanation: "Helping and respecting builds strong community.",
      },
      {
        prompt: "Community cleanliness improves:",
        options: ["Health", "Pollution", "Disease", "Conflict"],
        answerIndex: 0,
        explanation: "Clean surroundings reduce disease.",
      },
    ],
    4: [
      {
        prompt: "Which sector is most related to Nepal's economy?",
        options: ["Space research", "Agriculture and tourism", "Nuclear weapons", "Car industry"],
        answerIndex: 1,
        explanation: "Agriculture and tourism are major sectors.",
      },
      {
        prompt: "Remittance means money:",
        options: ["Borrowed from bank", "Sent home by people working abroad", "Printed by government", "Won in lottery"],
        answerIndex: 1,
        explanation: "Workers abroad send remittance home.",
      },
      {
        prompt: "Which activity helps local economy?",
        options: ["Buying imported goods only", "Supporting local products", "Wasting resources", "Avoiding work"],
        answerIndex: 1,
        explanation: "Buying local keeps money in community.",
      },
      {
        prompt: "A budget is:",
        options: ["Only income", "Only expenses", "Plan of income and expenses", "List of friends"],
        answerIndex: 2,
        explanation: "Budget plans income and spending.",
      },
      {
        prompt: "Which is an example of saving?",
        options: ["Spending all pocket money", "Depositing money in bank", "Destroying coins", "Borrowing more"],
        answerIndex: 1,
        explanation: "Keeping money aside for future is saving.",
      },
    ],
    5: [
      {
        prompt: "Which of these is a natural resource?",
        options: ["Plastic", "Iron ore", "Brick", "Glass"],
        answerIndex: 1,
        explanation: "Iron ore is found in nature and used to make things.",
      },
      {
        prompt: "Deforestation mainly leads to:",
        options: ["More rainfall", "Soil erosion", "More animals", "Cleaner air"],
        answerIndex: 1,
        explanation: "Removing trees exposes soil to erosion.",
      },
      {
        prompt: "Which practice protects the environment?",
        options: ["Throwing garbage in rivers", "Recycling waste", "Burning plastic", "Hunting animals"],
        answerIndex: 1,
        explanation: "Recycling reduces waste.",
      },
      {
        prompt: "Using public transport instead of many private cars helps by:",
        options: ["Increasing pollution", "Reducing traffic and pollution", "Wasting fuel", "Making roads dirty"],
        answerIndex: 1,
        explanation: "Fewer vehicles reduce congestion and emissions.",
      },
      {
        prompt: "Planting trees in cities mainly:",
        options: ["Raises noise", "Cleans air", "Wastes water", "Removes soil"],
        answerIndex: 1,
        explanation: "Trees absorb pollutants and give oxygen.",
      },
    ],
  };

  const chosen = socialLevels[levelNumber] || socialLevels[1];

  return chosen.map((q, index) => ({
    id: `${levelId}-q${index + 1}`,
    prompt: q.prompt,
    options: q.options,
    answerIndex: q.answerIndex,
    explanation: q.explanation,
    topic,
    difficulty: baseDifficulty,
  }));
}

async function run() {
  for (const subject of subjects) {
    const subjectRef = db.collection("subjects").doc(subject.id);
    await subjectRef.set({ title: subject.title }, { merge: true });

    for (let levelIndex = 0; levelIndex < subject.levels.length; levelIndex += 1) {
      const level = subject.levels[levelIndex];
      const topicId = topicIdFromTopic(level.topic);
      const topicRef = subjectRef.collection("topics").doc(topicId);
      const levelRef = topicRef.collection("levels").doc(level.id);

      await topicRef.set({ title: level.topic }, { merge: true });
      await levelRef.set({ title: level.title }, { merge: true });

      const difficultyBase = Math.min(5, levelIndex + 1);
      const questions = makeQuestions(subject.id, level.id, level.topic, difficultyBase);
      const batch = db.batch();

      for (const question of questions) {
        const questionRef = levelRef.collection("questions").doc(question.id);
        batch.set(
          questionRef,
          {
            prompt: question.prompt,
            options: question.options,
            answerIndex: question.answerIndex,
            explanation: question.explanation,
            topic: question.topic,
            difficulty: question.difficulty,
          },
          { merge: true }
        );
      }
      await batch.commit();
    }
  }

  console.log("Seed complete for all subjects and levels.");
}

run().catch((error) => {
  console.error("Seed failed:", error);
  process.exit(1);
});
