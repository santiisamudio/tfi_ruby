class Catalog::Synchronize
  FIELD_MAPPING = {
    "enunciado" => :clue,
    "enumeracion" => :enumeration,
    "respuesta" => :answer,
    "definiciones" => :definitions,
    "indicadores" => :indicators,
    "material" => :material,
    "tipo" => :puzzle_type,
    "dificultad" => :difficulty,
    "ayuda" => :hint,
    "explicacion" => :explanation,
    "autor" => :author
  }.freeze
  LIST_FIELDS = %w[definiciones indicadores material].freeze

  def self.call(user: nil)
    new(source_url: AppSetting.first_or_create!.source_url, user: user).call
  end

  def initialize(source_url:, user:)
    @sync = CatalogSync.new(source_url: source_url, user: user, status: "failed")
  end

  def call
    @sync.validate!
    catalog = Catalog::Download.call(source_url: @sync.source_url)
    @sync.version = catalog.fetch("version")
    entries = catalog.fetch("cripticos")
    return record_failure(I18n.t("catalog.errors.empty_catalog", raise: true)) if entries.empty?

    CatalogSync.transaction do
      # Take the database write lock before checking the last version or changing cryptics.
      @sync.save!
      previous = CatalogSync.where(status: "success")
        .order(created_at: :desc, id: :desc).first
      if previous&.source_url == @sync.source_url && previous.version == @sync.version
        @sync.update!(status: "unchanged")
      else
        source_ids = entries.select { |entry| valid_source_id?(entry) }.map { |entry| entry.fetch("id") }
        id_counts = source_ids.tally
        valid_count = 0
        entries.each_with_index do |entry, index|
          if !valid_source_id?(entry)
            reject_entry(nil, [ I18n.t("catalog.errors.missing_source_id", position: index + 1, raise: true) ])
          elsif id_counts.fetch(entry.fetch("id")) > 1
            reject_entry(entry.fetch("id"), [ I18n.t("catalog.errors.duplicate_source_id", raise: true) ])
          else
            valid_count += 1 if import_entry(entry)
          end
        end
        if valid_count.zero?
          @sync.error_details << {
            "source_id" => nil, "messages" => [ I18n.t("catalog.errors.no_valid_cryptics", raise: true) ]
          }
          @sync.save!
        else
          absent_cryptics = Cryptic.active.where.not(source_id: source_ids).to_a
          absent_cryptics.each { |cryptic| cryptic.deactivate! }
          @sync.deactivated_count = absent_cryptics.size
          @sync.update!(status: "success")
        end
      end
    end
    @sync
  rescue Catalog::Download::Error => error
    record_failure(error.message)
  end

  private
    def valid_source_id?(entry)
      entry.is_a?(Hash) && entry["id"].is_a?(String) && entry["id"].present?
    end

    def import_entry(entry)
      invalid_fields = FIELD_MAPPING.keys.reject { |field| valid_field_format?(field, entry[field]) }
      if invalid_fields.any?
        messages = invalid_fields.map { |field| I18n.t("catalog.errors.invalid_field", field: field, raise: true) }
        reject_entry(entry.fetch("id"), messages)
        return
      end

      cryptic = Cryptic.find_or_initialize_by(source_id: entry.fetch("id"))
      attributes = FIELD_MAPPING.to_h { |source, target| [ target, entry[source] ] }
      cryptic.assign_attributes(attributes.merge(active: true))
      unless cryptic.valid?
        reject_entry(entry.fetch("id"), cryptic.errors.full_messages)
        return
      end
      return true unless cryptic.has_changes_to_save?

      counter = cryptic.new_record? ? :created_count : :updated_count
      cryptic.save!
      @sync[counter] += 1
      true
    end

    def valid_field_format?(field, value)
      if LIST_FIELDS.include?(field)
        value.is_a?(Array)
      else
        value.is_a?(String)
      end
    end

    def reject_entry(source_id, messages)
      @sync.rejected_count += 1
      @sync.error_details << { "source_id" => source_id, "messages" => messages }
    end

    def record_failure(message)
      @sync.error_details = [ { "source_id" => nil, "messages" => [ message ] } ]
      @sync.save!
      @sync
    end
end
