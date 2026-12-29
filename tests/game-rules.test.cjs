const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');

const html = fs.readFileSync('index.html', 'utf8');
const script = html.match(/<script>([\s\S]*?)<\/script>/)?.[1];
if (!script) throw new Error('Game script not found');

function section(start, end) {
  const from = script.indexOf(start);
  const to = script.indexOf(end, from);
  if (from < 0 || to < 0) throw new Error('Could not extract ' + start);
  return script.slice(from, to);
}

const gameFunctions = [
  section('function legal(', 'function tapToken('),
  section('function moveToken(', 'function capture('),
  section('function capture(', 'function nextTurn('),
  section('function registerDice(', 'function rollNextDie('),
  section('function rollNextDie(', 'function finishDiceTurn('),
  section('function finishDiceTurn(', 'function chooseDie(')
].join('\n');

function makeGame({ mode = 'solo', players = [], rolls = [], consecutiveSix = 0, dice = [], used = [], pendingDice = 0 } = {}) {
  const rollQueue = [...rolls];
  const context = {
    colors: ['red', 'green', 'yellow', 'blue'],
    names: { red: 'Red', green: 'Green', yellow: 'Yellow', blue: 'Blue' },
    starts: [0, 13, 26, 39],
    safe: [0, 8, 13, 21, 26, 34, 39, 47],
    players,
    settings: { extraSix: 'yes', tripleSix: 'yes', sound: 'off' },
    dice,
    used,
    selectedDie: 0,
    armedToken: null,
    pendingDice,
    consecutiveSix,
    turnRolledSix: false,
    gameOver: false,
    turn: 0,
    turnAdvanced: 0,
    $: () => ({ value: mode }),
    checkGameEnd() { return false; },
    render() {},
    log() {},
    playSound() {}
  };
  context.rollDie = () => rollQueue.shift();
  context.nextTurn = () => { context.turnAdvanced++; context.consecutiveSix = 0; };
  vm.createContext(context);
  vm.runInContext(gameFunctions, context);
  return context;
}

test('a token leaves home only on six and cannot overshoot home', () => {
  const game = makeGame();
  const player = { tokens: [-1, 0, 50, 51, 52, 56, 57] };
  assert.deepEqual(Array.from(game.legal(player, 6), move => move.i), [0, 1, 2, 3]);
  assert.deepEqual(Array.from(game.legal(player, 1), move => move.i), [1, 2, 3, 4, 5]);
});

test('an enemy token is captured on an unprotected square', () => {
  const red = { color: 'red', team: 0, tokens: [10, -1, -1, -1], finished: 0 };
  const green = { color: 'green', team: 1, tokens: [49, -1, -1, -1], finished: 0 };
  const game = makeGame({ players: [red, green] });
  assert.equal(game.capture(red, 0), true);
  assert.equal(green.tokens[0], -1);
});

test('safe squares protect tokens from capture', () => {
  const red = { color: 'red', team: 0, tokens: [0, -1, -1, -1], finished: 0 };
  const green = { color: 'green', team: 1, tokens: [39, -1, -1, -1], finished: 0 };
  const game = makeGame({ players: [red, green] });
  assert.equal(game.capture(red, 0), false);
  assert.equal(green.tokens[0], 39);
});

test('a teammate cannot capture another teammate in team mode', () => {
  const red = { color: 'red', team: 0, tokens: [10, -1, -1, -1], finished: 0 };
  const yellow = { color: 'yellow', team: 0, tokens: [36, -1, -1, -1], finished: 0 };
  const game = makeGame({ mode: 'team', players: [red, yellow] });
  assert.equal(game.capture(red, 0), false);
  assert.equal(yellow.tokens[0], 36);
});

test('four consecutive sixes end the turn', () => {
  const game = makeGame({ consecutiveSix: 2 });
  assert.equal(game.registerDice([6, 6]), false);
  assert.equal(game.turnAdvanced, 1);
});

test('a non-six breaks the consecutive-six count', () => {
  const game = makeGame({ consecutiveSix: 2 });
  assert.equal(game.registerDice([6, 3, 6]), true);
  assert.equal(game.consecutiveSix, 1);
  assert.equal(game.turnAdvanced, 0);
});

test('sequential dice mode automatically rolls the next die and permits a different token', () => {
  const player = { color: 'red', team: 0, type: 'human', left: false, tokens: [10, 5, -1, -1], finished: 0 };
  const game = makeGame({ players: [player], rolls: [3, 4], pendingDice: 2 });
  game.rollNextDie();
  game.moveToken('red', 0);
  assert.equal(player.tokens[0], 13);
  assert.deepEqual(Array.from(game.dice), [3, 4]);
  assert.deepEqual(Array.from(game.used), [true, false]);
  assert.equal(game.selectedDie, 1);
  game.moveToken('red', 1);
  assert.equal(player.tokens[1], 9);
  assert.equal(game.turnAdvanced, 1);
});
