/// Display data for the game screens, plus sample values for their layouts.
library;

typedef BoardTile = ({int value, bool played});
typedef BoardCategory = ({String name, List<BoardTile> tiles});
typedef PlayerScore = ({String name, int score});
typedef ReviewItem = ({
  String question,
  String? chosen,
  String correct,
  int timeTakenMs,
});

const sampleBoard = <BoardCategory>[
  (name: 'Science', tiles: _sampleTiles),
  (name: 'History', tiles: _sampleTilesPlayed),
  (name: 'Entertainment: Video Games', tiles: _sampleTiles),
  (name: 'Geography', tiles: _sampleTilesPlayed),
  (name: 'Sports', tiles: _sampleTiles),
];

const _sampleTiles = <BoardTile>[
  (value: 100, played: true),
  (value: 200, played: false),
  (value: 300, played: false),
  (value: 400, played: false),
  (value: 500, played: false),
];

const _sampleTilesPlayed = <BoardTile>[
  (value: 100, played: false),
  (value: 200, played: true),
  (value: 300, played: false),
  (value: 400, played: true),
  (value: 500, played: false),
];

const samplePlayers = <PlayerScore>[
  (name: 'Yousif', score: 700),
  (name: 'Nadine', score: 1100),
  (name: 'Philo', score: 400),
];

const sampleQuestion = 'Which planet in our solar system has the shortest day?';

const sampleAnswers = ['Jupiter', 'Mercury', 'Saturn', 'Neptune'];

const sampleReview = <ReviewItem>[
  (
    question: 'Which planet in our solar system has the shortest day?',
    chosen: 'Jupiter',
    correct: 'Jupiter',
    timeTakenMs: 6400,
  ),
  (
    question: 'In which year did the Berlin Wall fall?',
    chosen: '1991',
    correct: '1989',
    timeTakenMs: 11200,
  ),
  (
    question: 'Which game series features the character Master Chief?',
    chosen: null,
    correct: 'Halo',
    timeTakenMs: 20000,
  ),
];
