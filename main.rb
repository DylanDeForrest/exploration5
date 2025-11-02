class LaunchDiscussionWorkflow
  def initialize(discussion, host, participants_email_string)
    @discussion = discussion
    @host = host
    @participants_email_string = participants_email_string
    @participants = []
  end

  def run
    return unless valid_discussion?

    ActiveRecord::Base.transaction do
      @discussion.save!
      create_discussion_roles
    end
  end

  def generate_participant_users
    return if @participants_email_string.blank?

    emails = extract_emails(@participants_email_string)
    @participants = emails.map do |email|
      User.create(email: email, password: Devise.friendly_token)
    end
  end

  private

  def extract_emails(email_string)
    email_string.split.map(&:downcase).uniq
  end

  def create_discussion_roles
    create_role(@host, :host)
    @participants.each { |user| create_role(user, :participant) }
  end

  def create_role(user, role)
    DiscussionRole.create!(discussion: @discussion, user: user, role: role)
  end

  def valid_discussion?
    @discussion.present? && @host.present?
  end
end

# Usage
discussion = Discussion.new(title: "fake", ...)
host = User.find(42)
participants = "fake1@example.com\nfake2@example.com\nfake3@example.com"

workflow = LaunchDiscussionWorkflow.new(discussion, host, participants)
workflow.generate_participant_users
workflow.run
