require "rails_helper"

RSpec.feature "Visitor signs in" do
  scenario "with valid email and password" do
    create_user "user@example.com", "password"
    sign_in_with "user@example.com", "password"

    expect_user_to_be_signed_in
  end

  scenario "with valid mixed-case email and password " do
    create_user "user.name@example.com", "password"
    sign_in_with "User.Name@example.com", "password"

    expect_user_to_be_signed_in
  end

  scenario "after being redirected from a protected page" do
    create_user "user@example.com", "password"
    visit new_admin_route_path
    expect(page).to have_current_path(signin_path)

    sign_in_with "user@example.com", "password"

    expect_user_to_be_signed_in
    expect(page).to have_current_path(new_admin_route_path)
  end

  scenario "tries with invalid password" do
    create_user "user@example.com", "password"
    sign_in_with "user@example.com", "wrong_password"

    expect_page_to_display_sign_in_error
    expect_user_to_be_signed_out
  end

  scenario "tries with invalid email" do
    sign_in_with "unknown.email@example.com", "password"

    expect_page_to_display_sign_in_error
    expect_user_to_be_signed_out
  end

  private

  def create_user(email, password)
    create(:user, email: email, password: password)
  end

  def expect_page_to_display_sign_in_error
    expect(page.body).to have_content("Email + password don't match")
  end
end
