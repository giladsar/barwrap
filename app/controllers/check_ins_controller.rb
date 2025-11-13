class CheckInsController < ApplicationController
  before_action :nearby, only: [:new_checkin]

  def new
    @place = Place.find(params[:place_id])
    @checkin = CheckIn.new
  end

  def create
    if params[:place_id].present?
      @place = Place.find(params[:place_id])
    end
    @checkin = CheckIn.new(set_params)
    @checkin.user = current_user
    @checkin.place = @place
    if @checkin.save
      redirect_to place_path(@place)
    else
      render :new
    end
  end

  def new_checkin
    @check_in = CheckIn.new
  end

  def create_checkin
    @place = params[:check_in][:place_id]
    if !@place.nil?
       @checkin = CheckIn.new(set_params)
       @checkin.user = current_user
       @checkin.place = Place.find(@place.to_i)
       if @checkin.save
        redirect_to place_path(@checkin.place)
      else
        render :new
      end
  end

  end

  def index
    if params[:filtered] == "true"
      @user_follows = current_user.followings
      @checkins = @user_follows.flat_map do |friend|
        friend.check_ins.to_a
      end
      @checkins.sort_by!(&:created_at)
      @checkins.reverse!
    else
      @checkins = CheckIn.all.sort_by(&:created_at).reverse
    end
  end

  private

  def nearby
    @places = Place.geocoded
    @nearby_places = @places.near(fetch_location, 1)
  end

  def fetch_location
    [params[:lat] , params[:long]]
  end

  def set_params
    params.require(:check_in).permit(:comment, :type_of_music, :photo, :photo_cache)
  end
end
