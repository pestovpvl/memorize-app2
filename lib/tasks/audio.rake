require "aws-sdk-s3"

namespace :audio do
  desc "Move Card word_audio ActiveStorage objects to S3_AUDIO_PREFIX. Use APPLY=true to copy, update DB, and delete old objects."
  task move_word_audio_to_prefix: :environment do
    prefix = ENV["S3_AUDIO_PREFIX"].to_s.strip.delete_prefix("/").delete_suffix("/")
    dry_run = ENV["APPLY"] != "true"
    delete_missing = ENV["DELETE_MISSING"] == "true"
    target_service_name = ENV["TARGET_SERVICE_NAME"].presence

    if prefix.blank?
      abort "S3_AUDIO_PREFIX is blank. Refusing to move audio objects without a target prefix."
    end

    configs =
      Rails.configuration.active_storage.service_configurations ||
      ActiveStorage::Blob.services.instance_variable_get(:@configurations)
    clients = {}

    config_value = lambda do |config, key|
      config[key.to_s] || config[key.to_sym]
    end

    s3_config = lambda do |service_name|
      config = configs[service_name.to_s] || configs[service_name.to_sym]
      raise KeyError, "ActiveStorage service #{service_name.inspect} is not configured" unless config

      unless config_value.call(config, :service).to_s == "S3"
        raise ArgumentError, "ActiveStorage service #{service_name.inspect} is not S3"
      end

      config
    end

    s3_client = lambda do |service_name|
      clients[service_name.to_s] ||= begin
        config = s3_config.call(service_name)

        Aws::S3::Client.new(
          access_key_id: config_value.call(config, :access_key_id),
          secret_access_key: config_value.call(config, :secret_access_key),
          region: config_value.call(config, :region),
          endpoint: config_value.call(config, :endpoint),
          force_path_style: config_value.call(config, :force_path_style)
        )
      end
    end

    remove_missing_blob = lambda do |blob, old_key|
      if dry_run || !delete_missing
        puts "MISSING blob=#{blob.id} key=#{old_key}. Set APPLY=true DELETE_MISSING=true to remove DB records."
        next false
      end

      blob.attachments.destroy_all
      blob.destroy!
      puts "DELETED missing blob DB records blob=#{blob.id} key=#{old_key}"
      true
    end

    blobs = ActiveStorage::Blob
      .joins(:attachments)
      .where(active_storage_attachments: { record_type: "Card", name: "word_audio" })
      .distinct

    puts "Mode: #{dry_run ? "dry-run" : "apply"}"
    puts "Target prefix: #{prefix}/"
    puts "Target service: #{target_service_name.presence || "same as current blob service"}"
    puts "Delete missing DB records: #{delete_missing ? "yes" : "no"}"
    puts "Candidate blobs: #{blobs.count}"

    moved = 0
    skipped = 0
    missing = 0
    deleted_missing = 0
    failed = 0

    blobs.find_each do |blob|
      if blob.key.start_with?("#{prefix}/")
        skipped += 1
        puts "SKIP blob=#{blob.id} already under prefix key=#{blob.key}"
        next
      end

      old_key = blob.key
      source_service_name = blob.service_name
      destination_service_name = target_service_name || source_service_name
      destination_key = "#{prefix}/#{old_key}"

      begin
        source_config = s3_config.call(source_service_name)
        destination_config = s3_config.call(destination_service_name)
        destination_client = s3_client.call(destination_service_name)

        puts "MOVE blob=#{blob.id} service=#{source_service_name}->#{destination_service_name} key=#{old_key}->#{destination_key}"

        if dry_run
          moved += 1
          next
        end

        destination_client.copy_object(
          bucket: config_value.call(destination_config, :bucket),
          key: destination_key,
          copy_source: "#{config_value.call(source_config, :bucket)}/#{old_key}"
        )

        blob.update_columns(
          key: destination_key,
          service_name: destination_service_name,
          updated_at: Time.current
        )

        s3_client.call(source_service_name).delete_object(
          bucket: config_value.call(source_config, :bucket),
          key: old_key
        )

        moved += 1
      rescue Aws::S3::Errors::NoSuchKey, Aws::S3::Errors::NotFound
        missing += 1
        deleted_missing += 1 if remove_missing_blob.call(blob, old_key)
      rescue => error
        failed += 1
        warn "FAILED blob=#{blob.id} key=#{blob.key}: #{error.class}: #{error.message}"
      end
    end

    puts "Done. moved=#{moved} skipped=#{skipped} missing=#{missing} deleted_missing=#{deleted_missing} failed=#{failed}"
    puts "Dry-run only. Re-run with APPLY=true to modify S3 and DB." if dry_run
  end
end
