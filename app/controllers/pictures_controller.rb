class PicturesController < ApplicationController
    before_action :authenticate_user!

    def index
        @pictures = Picture.with_attached_preview.with_attached_file.shuffle
    end

    def update
        Picture.find(params[:id]).increment!(:point, 1)
    end
end
