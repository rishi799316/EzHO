/// Custom feedback map for Physics and Chemistry demo questions
/// Maps questionId + selectedIndex to specific feedback

class CustomFeedbackMap {
  static final Map<String, Map<int, String>> feedbackMap = {
    // ==================== PHYSICS ====================
    // Level 1: Motion
    'p1q1': {
      1: '❌ Your answer: Living things\n🧠 Explanation: Living things are studied in biology, not physics. Physics focuses on the fundamental laws governing matter and energy.\n✅ Correct answer: Matter and energy\nPhysics is the science that studies how matter behaves and how energy works in the universe.',
      0: '❌ Your answer: Living things\n🧠 Explanation: Living things are studied in biology, not physics. Physics focuses on the fundamental laws governing matter and energy.\n✅ Correct answer: Matter and energy\nPhysics is the science that studies how matter behaves and how energy works in the universe.',
      2: '❌ Your answer: Plants\n🧠 Explanation: Plants are part of biology. Physics is broader - it studies the fundamental principles of matter and energy that apply to everything.\n✅ Correct answer: Matter and energy\nPhysics is the science that studies how matter behaves and how energy works in the universe.',
      3: '❌ Your answer: Chemicals only\n🧠 Explanation: Chemistry studies chemicals and their reactions. Physics is broader and studies matter and energy in general.\n✅ Correct answer: Matter and energy\nPhysics is the science that studies how matter behaves and how energy works in the universe.',
    },
    'p1q2': {
      0: '❌ Your answer: Foot\n🧠 Explanation: Foot is an imperial unit of measurement, not the SI unit. SI units are the international standard used in science worldwide.\n✅ Correct answer: Meter\nThe meter (m) is the SI standard unit for measuring length, accepted globally in scientific work.',
      1: '❌ Your answer: Kilometer\n🧠 Explanation: While kilometer is metric, it\'s derived from the meter. The base SI unit of length is the meter.\n✅ Correct answer: Meter\nThe meter (m) is the SI standard unit for measuring length, accepted globally in scientific work.',
      3: '❌ Your answer: Inch\n🧠 Explanation: Inch is another imperial unit. SI units are metric-based and used internationally in science.\n✅ Correct answer: Meter\nThe meter (m) is the SI standard unit for measuring length, accepted globally in scientific work.',
    },
    'p1q3': {
      0: '❌ Your answer: Stops\n🧠 Explanation: Stopping is the opposite of moving. Speed measures how fast something is in motion, not when it stops.\n✅ Correct answer: Moves\nSpeed is the rate at which an object changes its position - how quickly it travels from one place to another.',
      2: '❌ Your answer: Falls\n🧠 Explanation: Falling is one type of motion, but speed measures all kinds of motion, not just vertical movement.\n✅ Correct answer: Moves\nSpeed is the rate at which an object changes its position - how quickly it travels from one place to another.',
      3: '❌ Your answer: Breaks\n🧠 Explanation: Breaking relates to force and structure, not motion. Speed specifically measures how fast something moves.\n✅ Correct answer: Moves\nSpeed is the rate at which an object changes its position - how quickly it travels from one place to another.',
    },
    'p1q4': {
      0: '❌ Your answer: Magnetism\n🧠 Explanation: Magnetism affects charged particles and magnetic materials, but gravity is the universal force that pulls all objects downward.\n✅ Correct answer: Gravity\nGravity is the force that attracts all objects toward Earth\'s center, causing them to fall when released.',
      2: '❌ Your answer: Electricity\n🧠 Explanation: Electricity affects charged particles but doesn\'t pull uncharged objects downward. Gravity is universal.\n✅ Correct answer: Gravity\nGravity is the force that attracts all objects toward Earth\'s center, causing them to fall when released.',
      3: '❌ Your answer: Wind\n🧠 Explanation: Wind is air movement and can push objects around, but it\'s not what makes things fall first. Gravity is the constant downward force.\n✅ Correct answer: Gravity\nGravity is the force that attracts all objects toward Earth\'s center, causing them to fall when released.',
    },

    // Level 2: Forces
    'p2q1': {
      0: '❌ Your answer: Joule\n🧠 Explanation: Joule is the unit of energy, not force. The unit of force is named after Isaac Newton.\n✅ Correct answer: Newton\nForce measures the push or pull on an object, measured in Newtons (N).',
      2: '❌ Your answer: Watt\n🧠 Explanation: Watt measures power (energy per time), not force. Force is measured in Newtons.\n✅ Correct answer: Newton\nForce measures the push or pull on an object, measured in Newtons (N).',
      3: '❌ Your answer: Pascal\n🧠 Explanation: Pascal measures pressure (force per area), not force itself. The unit of force is Newton.\n✅ Correct answer: Newton\nForce measures the push or pull on an object, measured in Newtons (N).',
    },
    'p2q2': {
      0: '❌ Your answer: Distance\n🧠 Explanation: Distance is how far something travels. Acceleration is about how quickly velocity changes, not distance.\n✅ Correct answer: Velocity\nAcceleration measures how fast an object\'s velocity is changing over time.',
      2: '❌ Your answer: Mass\n🧠 Explanation: Mass is the amount of matter. Acceleration is about how velocity changes, which depends on force and mass.\n✅ Correct answer: Velocity\nAcceleration measures how fast an object\'s velocity is changing over time.',
      3: '❌ Your answer: Pressure\n🧠 Explanation: Pressure is force per area. Acceleration specifically measures the rate of change of velocity.\n✅ Correct answer: Velocity\nAcceleration measures how fast an object\'s velocity is changing over time.',
    },
    'p2q3': {
      0: '❌ Your answer: Velocity\n🧠 Explanation: Velocity has both magnitude and direction, making it a vector quantity. Speed only has magnitude.\n✅ Correct answer: Speed\nSpeed is scalar because it only describes how fast something moves, without direction.',
      1: '❌ Your answer: Displacement\n🧠 Explanation: Displacement includes direction (from start to end point), making it a vector. Speed is scalar.\n✅ Correct answer: Speed\nSpeed is scalar because it only describes how fast something moves, without direction.',
      3: '❌ Your answer: Force\n🧠 Explanation: Force has both magnitude and direction, making it a vector. Speed only has magnitude.\n✅ Correct answer: Speed\nSpeed is scalar because it only describes how fast something moves, without direction.',
    },
    'p2q4': {
      1: '❌ Your answer: Second law of motion\n🧠 Explanation: The second law relates force, mass, and acceleration (F=ma). Inertia is explained by the first law.\n✅ Correct answer: First law of motion\nNewton\'s first law states that objects stay at rest or in motion unless acted upon by a force - this is inertia.',
      2: '❌ Your answer: Third law of motion\n🧠 Explanation: The third law is about action-reaction pairs. Inertia is the concept in Newton\'s first law.\n✅ Correct answer: First law of motion\nNewton\'s first law states that objects stay at rest or in motion unless acted upon by a force - this is inertia.',
      3: '❌ Your answer: Law of gravitation\n🧠 Explanation: The law of gravitation explains attraction between masses. Inertia is explained in Newton\'s first law of motion.\n✅ Correct answer: First law of motion\nNewton\'s first law states that objects stay at rest or in motion unless acted upon by a force - this is inertia.',
    },

    // ==================== CHEMISTRY ====================
    // Level 1: Atoms
    'c1q1': {
      0: '❌ Your answer: Cells\n🧠 Explanation: Cells are the basic unit of life in biology. Atoms are much smaller and are the building blocks of all matter.\n✅ Correct answer: Protons, neutrons, electrons\nEvery atom contains three types of particles: protons (positive), neutrons (neutral), and electrons (negative).',
      1: '❌ Your answer: Molecules only\n🧠 Explanation: Molecules are made of atoms bonded together. An atom itself contains smaller subatomic particles.\n✅ Correct answer: Protons, neutrons, electrons\nEvery atom contains three types of particles: protons (positive), neutrons (neutral), and electrons (negative).',
      3: '❌ Your answer: Water\n🧠 Explanation: Water (H₂O) is a molecule made of atoms. Atoms are the fundamental units.\n✅ Correct answer: Protons, neutrons, electrons\nEvery atom contains three types of particles: protons (positive), neutrons (neutral), and electrons (negative).',
    },
    'c1q2': {
      1: '❌ Your answer: O2\n🧠 Explanation: O₂ is a molecule with two oxygen atoms. The symbol for a single oxygen atom is just O.\n✅ Correct answer: O\nO is the standard chemical symbol for a single oxygen element.',
      2: '❌ Your answer: Ox\n🧠 Explanation: Ox is not a recognized chemical symbol. Single letter or two-letter combinations are used for elements.\n✅ Correct answer: O\nO is the standard chemical symbol for a single oxygen element.',
      3: '❌ Your answer: Os\n🧠 Explanation: Os is the symbol for osmium, not oxygen. Oxygen is represented simply as O.\n✅ Correct answer: O\nO is the standard chemical symbol for a single oxygen element.',
    },
    'c1q3': {
      0: '❌ Your answer: Electrons\n🧠 Explanation: Electrons orbit outside the nucleus. The nucleus contains the heavy particles.\n✅ Correct answer: Protons and neutrons\nThe nucleus is the dense center of an atom containing protons (positive) and neutrons (neutral).',
      2: '❌ Your answer: Just protons\n🧠 Explanation: The nucleus contains both protons and neutrons together. Neutrons provide stability to the nucleus.\n✅ Correct answer: Protons and neutrons\nThe nucleus is the dense center of an atom containing protons (positive) and neutrons (neutral).',
      3: '❌ Your answer: Photons\n🧠 Explanation: Photons are particles of light, not part of atomic structure. The nucleus contains protons and neutrons.\n✅ Correct answer: Protons and neutrons\nThe nucleus is the dense center of an atom containing protons (positive) and neutrons (neutral).',
    },
    'c1q4': {
      0: '❌ Your answer: Proton\n🧠 Explanation: Protons are inside the nucleus. Electrons are found in orbits outside the nucleus.\n✅ Correct answer: Electron\nElectrons orbit in shells around the nucleus, away from the dense center.',
      1: '❌ Your answer: Neutron\n🧠 Explanation: Neutrons are inside the nucleus. Electrons are the particles that orbit outside.\n✅ Correct answer: Electron\nElectrons orbit in shells around the nucleus, away from the dense center.',
      3: '❌ Your answer: Photon\n🧠 Explanation: Photons are light particles, not part of atoms. Electrons are the negatively charged particles in atoms.\n✅ Correct answer: Electron\nElectrons orbit in shells around the nucleus, away from the dense center.',
    },

    // Level 2: Bonding
    'c2q1': {
      0: '❌ Your answer: Share electrons\n🧠 Explanation: Sharing electrons creates covalent bonds. Ionic bonds involve electron transfer between atoms.\n✅ Correct answer: Transfer electrons\nIonic bonding occurs when one atom completely transfers electrons to another atom, creating charged ions that attract.',
      2: '❌ Your answer: Share protons\n🧠 Explanation: Protons stay in nuclei and don\'t participate in bonding. Ionic bonds form when electrons are transferred.\n✅ Correct answer: Transfer electrons\nIonic bonding occurs when one atom completely transfers electrons to another atom, creating charged ions that attract.',
      3: '❌ Your answer: Merge nuclei\n🧠 Explanation: Nuclei never merge in chemical bonding - that\'s nuclear fusion. Ionic bonds involve electron transfer.\n✅ Correct answer: Transfer electrons\nIonic bonding occurs when one atom completely transfers electrons to another atom, creating charged ions that attract.',
    },
    'c2q2': {
      0: '❌ Your answer: Neutrons\n🧠 Explanation: The number of neutrons varies (isotopes have different neutron counts). Atomic number is defined by protons.\n✅ Correct answer: Protons\nAtomic number = number of protons. This is what defines which element an atom is.',
      2: '❌ Your answer: Electrons + neutrons\n🧠 Explanation: That would be mass number. Atomic number specifically counts only protons.\n✅ Correct answer: Protons\nAtomic number = number of protons. This is what defines which element an atom is.',
      3: '❌ Your answer: Shells\n🧠 Explanation: Shells are electron orbits, not the defining factor. Atomic number is determined by proton count.\n✅ Correct answer: Protons\nAtomic number = number of protons. This is what defines which element an atom is.',
    },
    'c2q3': {
      0: '❌ Your answer: Electron\n🧠 Explanation: Electrons carry negative charge. Neutrons are the particles with no charge.\n✅ Correct answer: Neutron\nNeutrons have zero charge, making them electrically neutral.',
      1: '❌ Your answer: Proton\n🧠 Explanation: Protons carry positive charge. Neutrons are neutral.\n✅ Correct answer: Neutron\nNeutrons have zero charge, making them electrically neutral.',
      3: '❌ Your answer: Ion\n🧠 Explanation: Ions are charged atoms or molecules. Neutrons are the uncharged particles in nuclei.\n✅ Correct answer: Neutron\nNeutrons have zero charge, making them electrically neutral.',
    },
    'c2q4': {
      0: '❌ Your answer: 1\n🧠 Explanation: pH 1 is very acidic. Neutral solutions have pH 7.\n✅ Correct answer: 7\nNeutral water has pH 7. Below 7 is acidic, above 7 is basic.',
      1: '❌ Your answer: 5\n🧠 Explanation: pH 5 is slightly acidic. Neutral water has pH 7.\n✅ Correct answer: 7\nNeutral water has pH 7. Below 7 is acidic, above 7 is basic.',
      3: '❌ Your answer: 10\n🧠 Explanation: pH 10 is basic. Neutral pure water has pH 7.\n✅ Correct answer: 7\nNeutral water has pH 7. Below 7 is acidic, above 7 is basic.',
    },
  };

  /// Get custom feedback for a question
  static String? getFeedback(String questionId, int selectedIndex) {
    return feedbackMap[questionId]?[selectedIndex];
  }

  /// Check if custom feedback exists for this question and option
  static bool hasFeedback(String questionId, int selectedIndex) {
    return feedbackMap[questionId]?.containsKey(selectedIndex) ?? false;
  }
}
