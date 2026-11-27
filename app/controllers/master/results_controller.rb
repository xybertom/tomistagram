class Master::ResultsController < ApplicationController
    before_action :authenticate_master_user!

    def show
    end

    def new
        @pictures = Picture.includes(:user).with_attached_preview.with_attached_file.order(point: :desc)
    end

    def create
        Picture.update_all(special_reward: false)
        Picture.find(params[:id]).update!(special_reward: true)
    end

    def presentation
        pictures = Picture.includes(:user).order(point: :desc).limit(3)
        @first = pictures.first
        @second = pictures.second
        @third = pictures.third
        @special = Picture.includes(:user).find_by(special_reward: true)
    end
end
