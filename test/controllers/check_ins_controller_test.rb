require 'test_helper'

class CheckInsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:regular)
  end

  test 'friends feed shows newest check-ins first' do
    sign_in @user

    get check_ins_path(filtered: 'true')
    assert_response :success

    body = response.body
    newer_comment = check_ins(:friend_one_recent).comment
    older_comment = check_ins(:friend_two_older).comment

    newer_index = body.index(newer_comment)
    older_index = body.index(older_comment)

    assert_not_nil newer_index, 'expected the newer check-in to be rendered'
    assert_not_nil older_index, 'expected the older check-in to be rendered'
    assert newer_index < older_index, 'expected newest check-in to appear before older check-in'
  end
end
