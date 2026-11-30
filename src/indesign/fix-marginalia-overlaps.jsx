/*
  fix-marginalia-overlaps.jsx
  InDesign script (ExtendScript): moves marginal notes down so that they do not overlap.

  Marginal notes of the generated IDML are text frames anchored in the text (object style
  MARG_STYLE). InDesign does not keep anchored objects apart, so long notes anchored in
  neighbouring lines or paragraphs overlap. The script
    1. resets every marginal note to its original vertical offset (stored in a label on the
       first run), so it can be run again after the text has been edited;
    2. goes through the pages, sorts the notes of each page from top to bottom and moves a note
       down (larger anchor Y offset) when it starts less than MIN_GAP below the previous one;
    3. reports notes that could not be moved far enough (the bottom of the column stops them,
       see "Keep within top/bottom column boundaries") and notes in overset text.

  Run it from the Scripts panel (Window > Utilities > Scripts; copy the file into the folder
  shown by "Reveal in Explorer" of the User folder) when the text is final, and again after
  every change that moves the text. The whole run is one step of Edit > Undo.
  Not tested in InDesign yet (written without access to it).
*/

#target indesign

// object style of the marginal notes (idc:marginalia/@object-style in the configuration);
// written with a Unicode escape so that the file encoding does not matter
var MARG_STYLE = "Margin\u00E1lie";
// minimal vertical space between two notes, in points
var MIN_GAP = 4;
// label that keeps the original anchor Y offset of a note
var LABEL = "xidml-anchor-y0";

function collectNotes(doc) {
  var notes = [];
  for (var s = 0; s < doc.stories.length; s++) {
    var frames = doc.stories[s].textFrames; // text frames anchored in the story
    for (var f = 0; f < frames.length; f++) {
      if (frames[f].appliedObjectStyle.name === MARG_STYLE) {
        notes.push(frames[f]);
      }
    }
  }
  return notes;
}

function resetOffsets(notes) {
  for (var i = 0; i < notes.length; i++) {
    var n = notes[i];
    var y0 = n.extractLabel(LABEL);
    if (y0 === "") {
      n.insertLabel(LABEL, String(n.anchoredObjectSettings.anchorYoffset));
    } else {
      n.anchoredObjectSettings.anchorYoffset = parseFloat(y0);
    }
  }
}

function byTop(a, b) {
  return a.geometricBounds[0] - b.geometricBounds[0];
}

// Moves the note down by delta points; returns how far it really moved.
function moveDown(note, delta) {
  var settings = note.anchoredObjectSettings;
  var top = note.geometricBounds[0];
  var y = settings.anchorYoffset;
  settings.anchorYoffset = y + delta;
  if (note.geometricBounds[0] < top) {
    // the offset grows upwards in this setting: go the other way
    settings.anchorYoffset = y - delta;
  }
  return note.geometricBounds[0] - top;
}

function fixOverlaps(doc) {
  var notes = collectNotes(doc);
  var report = { notes: notes.length, moved: 0, stuck: [], overset: 0 };
  if (notes.length === 0) {
    return report;
  }
  resetOffsets(notes);
  doc.recompose();

  // group the notes by page
  var pages = {};
  var order = [];
  for (var i = 0; i < notes.length; i++) {
    var page = notes[i].parentPage;
    if (page === null) {
      report.overset++;
      continue;
    }
    var key = String(page.id);
    if (!pages.hasOwnProperty(key)) {
      pages[key] = { name: page.name, notes: [] };
      order.push(key);
    }
    pages[key].notes.push(notes[i]);
  }

  for (var p = 0; p < order.length; p++) {
    var list = pages[order[p]].notes.sort(byTop);
    var bottom = null;
    for (var k = 0; k < list.length; k++) {
      var note = list[k];
      if (bottom !== null && note.geometricBounds[0] < bottom + MIN_GAP) {
        var delta = bottom + MIN_GAP - note.geometricBounds[0];
        var moved = moveDown(note, delta);
        report.moved++;
        if (moved < delta - 0.1) {
          report.stuck.push(pages[order[p]].name);
        }
      }
      bottom = note.geometricBounds[2];
    }
  }
  return report;
}

function main() {
  if (app.documents.length === 0) {
    alert("Open the document first.");
    return;
  }
  var doc = app.activeDocument;
  var units = app.scriptPreferences.measurementUnit;
  app.scriptPreferences.measurementUnit = MeasurementUnits.POINTS;
  var report;
  try {
    report = fixOverlaps(doc);
  } finally {
    app.scriptPreferences.measurementUnit = units;
  }
  var text = "Marginal notes: " + report.notes + "\nMoved down: " + report.moved;
  if (report.stuck.length > 0) {
    text += "\nStill overlapping (bottom of the column reached) on pages: " + report.stuck.join(", ");
  }
  if (report.overset > 0) {
    text += "\nIn overset text (not placed): " + report.overset;
  }
  alert(text);
}

app.doScript(main, ScriptLanguage.JAVASCRIPT, undefined, UndoModes.ENTIRE_SCRIPT, "Fix marginal notes");
