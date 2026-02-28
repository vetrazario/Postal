# frozen_string_literal: true

class UpdateCampaignStatsJob < ApplicationJob
  queue_as :low

  def perform(campaign_id, event_type, email_log_id = nil)
    return unless campaign_id.present?
    
    stats = CampaignStats.find_or_initialize_for(campaign_id)
    
    case event_type
    when 'open'
      stats.increment_opened

      # Check uniqueness only for this specific email_log (O(1) instead of O(n))
      if email_log_id.present?
        already_opened = TrackingEvent
          .where(email_log_id: email_log_id, event_type: 'open')
          .where.not(id: TrackingEvent.where(email_log_id: email_log_id, event_type: 'open').order(:id).limit(1).select(:id))
          .exists?
        stats.increment!(:unique_opened) unless already_opened
      end

    when 'click'
      stats.increment_clicked

      if email_log_id.present?
        already_clicked = TrackingEvent
          .where(email_log_id: email_log_id, event_type: 'click')
          .where.not(id: TrackingEvent.where(email_log_id: email_log_id, event_type: 'click').order(:id).limit(1).select(:id))
          .exists?
        stats.increment!(:unique_clicked) unless already_clicked
      end

    when 'unsubscribe'
      stats.increment_unsubscribed
    end
    
    Rails.logger.info "Updated stats for campaign #{campaign_id}: #{event_type}"
  rescue StandardError => e
    Rails.logger.error "UpdateCampaignStatsJob error: #{e.message}\n#{e.backtrace.join("\n")}"
  end
end

