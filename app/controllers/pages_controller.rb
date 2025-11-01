class PagesController < ApplicationController
  skip_before_action :authenticate_user!

  def about; end

  def features; end

  def how_it_works; end

  def benefits; end
end
