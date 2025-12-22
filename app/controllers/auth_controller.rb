class AuthController < ApplicationController
  layout "auth"

  def login
  end

  def register
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if @user.save
      # Successful registration
      redirect_to login_path, notice: "Registration successful! Please login."
    else
      # Failed - show errors
      render :register, status: :unprocessable_entity
    end
  end

  def authenticate
    user = User.find_by(email: params[:email].downcase)

    if user&.authenticate(params[:password])
      if user.role === "user"
         session[:user_id] = user.id
         redirect_to root_path, notice: "Logged in successfully."
      else
          session[:user_id] = user.id
          redirect_to admin_dashboard_path, notice: "Logged in successfully as Admin."
      end

    else
      flash.now[:alert] = "Invalid email or password."
      render :login, status: :unprocessable_entity
    end
  end

  def logout
    session[:user_id] = nil
    redirect_to login_path, notice: "Logged out successfully."
  end

def change_password
  @user = current_user

  # GAMITIN ANG TAMANG PARAMS NAMES!
  if @user.authenticate(params[:current_password])
    if params[:password] == params[:password_confirmation]  # <-- ITO!
      if @user.update(password: params[:password])  # <-- ITO!
        flash[:success] = "Password changed successfully."
        redirect_to profile_path
      else
        # Manually add errors
        @user.errors.add(:password, "Failed to update password")
        render :change_password, status: :unprocessable_entity
      end
    else
      # Manually add errors
      @user.errors.add(:password_confirmation, "does not match")
      render :change_password, status: :unprocessable_entity
    end
  else
    # Manually add errors
    @user.errors.add(:current_password, "is incorrect")
    render :change_password, status: :unprocessable_entity
  end
end

  private

  def user_params
    params.require(:user).permit(
      :first_name,
      :last_name,
      :email,
      :password,
      :password_confirmation
    )
  end
end
