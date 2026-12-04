import '../models/question.dart';

Question _q(String text, String correct, List<String> options,
    [Difficulty d = Difficulty.easy]) =>
    Question(
      id: Question.makeId('General Knowledge', text),
      category: 'General Knowledge',
      difficulty: d,
      text: text,
      correctAnswer: correct,
      options: options,
    );

final List<Question> fakeQuestions = [
  _q('What is the capital of Egypt?', 'Cairo',
      ['Alexandria', 'Cairo', 'Luxor', 'Aswan']),
  _q('How many legs does a spider have?', '8', ['6', '10', '8', '12']),
  _q('Which planet is known as the Red Planet?', 'Mars',
      ['Mars', 'Venus', 'Jupiter', 'Saturn'], Difficulty.medium),
  _q('Who painted the Mona Lisa?', 'Leonardo da Vinci',
      ['Picasso', 'Van Gogh', 'Leonardo da Vinci', 'Monet'], Difficulty.medium),
  _q('What is the chemical symbol for gold?', 'Au',
      ['Ag', 'Gd', 'Go', 'Au'], Difficulty.hard),
];