module RussianPluralization
  extend ActiveSupport::Concern

  def pluralize_russian(number, one, two, five)
    number = number.to_i % 100
    return five if number >= 11 && number <= 14
  
    number %= 10
    return one if number == 1
    return two if number >= 2 && number <= 4
  
    five
  end
end
