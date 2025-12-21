class PageController < ApplicationController
  def home
  end

  def about
  end

  def contact
  end


  def events
  end

  def profile
    @user = current_user
  end

  def edit_profile
    @user = current_user
  end

  def edit_password
    @user = current_user
  end
end
