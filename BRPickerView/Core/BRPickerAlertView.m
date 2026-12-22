//
//  BRPickerAlertView.m
//  BRPickerViewDemo
//
//  Created by renbo on 2017/8/11.
//  Copyright © 2017 irenb. All rights reserved.
//
//  最新代码下载地址：https://github.com/agiapp/BRPickerView

#import "BRPickerAlertView.h"

@interface BRPickerAlertView ()
// 蒙层视图
@property (nonatomic, strong) UIView *maskBgView;
// 标题栏背景视图
@property (nonatomic, strong) UIView *titleBarView;
// 左边取消按钮
@property (nonatomic, strong) UIButton *cancelBtn;
// 右边确定按钮
@property (nonatomic, strong) UIButton *doneBtn;
// 中间标题
@property (nonatomic, strong) UILabel *titleLabel;

// 取消按钮离屏幕边缘的距离
@property (nonatomic, assign) CGFloat cancelBtnMargin;
// 确定按钮离屏幕边缘的距离
@property (nonatomic, assign) CGFloat doneBtnMargin;

@end

@implementation BRPickerAlertView

- (void)initUI {
    self.frame = self.keyView.bounds;
    // 设置子视图的宽度随着父视图变化
    self.autoresizingMask = UIViewAutoresizingFlexibleBottomMargin | UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    
    if (!self.pickerStyle.hiddenMaskView) {
        [self addSubview:self.maskBgView];
    }
    
    [self addSubview:self.alertView];
    
    // 是否隐藏标题栏
    if (!self.pickerStyle.hiddenTitleBarView) {
        [self.alertView addSubview:self.titleBarView];
        [self.alertView sendSubviewToBack:self.titleBarView];

        if (!self.pickerStyle.hiddenTitleLabel) {
            [self.titleBarView addSubview:self.titleLabel];
        }
        if (!self.pickerStyle.hiddenCancelBtn) {
            [self.titleBarView addSubview:self.cancelBtn];
            // 获取边距
            if (self.pickerStyle.cancelBtnFrame.origin.x < self.bounds.size.width / 2) {
                self.cancelBtnMargin = self.pickerStyle.cancelBtnFrame.origin.x;
            } else {
                self.cancelBtnMargin = self.bounds.size.width - self.pickerStyle.cancelBtnFrame.origin.x - self.pickerStyle.cancelBtnFrame.size.width;
            }
        }
        if (!self.pickerStyle.hiddenDoneBtn) {
            [self.titleBarView addSubview:self.doneBtn];
            // 获取边距
            if (self.pickerStyle.doneBtnFrame.origin.x < self.bounds.size.width / 2) {
                self.doneBtnMargin = self.pickerStyle.doneBtnFrame.origin.x;
            } else {
                self.doneBtnMargin = self.bounds.size.width - self.pickerStyle.doneBtnFrame.origin.x - self.pickerStyle.doneBtnFrame.size.width;
            }
        }
    }
}

#pragma mark - 适配横屏安全区域，更新子视图布局
-(void)layoutSubviews {
    [super layoutSubviews];
    if (!_alertView || !_alertView.superview) return;

    // 1. 更新 _alertView 居中和宽度（iPad / Duo / 宽屏限制 375）
    CGFloat height = CGRectGetHeight(_alertView.bounds);
    if (height > 0) {
        CGRect targetFrame = [self br_targetAlertFrameWithHeight:height];
        if (CGRectGetMinY(_alertView.frame) >= CGRectGetHeight(self.bounds) - 1.0f) {
            targetFrame.origin.y = CGRectGetHeight(self.bounds);
        }
        if (!CGRectEqualToRect(_alertView.frame, targetFrame)) {
            _alertView.frame = targetFrame;
        }
    }

    // 2. 同步 _alertView 内部所有直接子视图宽度（涵盖 titleBarView、UIPickerView、UIDatePicker、header/footer）
    CGFloat alertW = CGRectGetWidth(_alertView.bounds);
    for (UIView *subView in _alertView.subviews) {
        if (CGRectGetWidth(subView.frame) != alertW) {
            CGRect subFrame = subView.frame;
            subFrame.size.width = alertW;
            subFrame.origin.x = 0;
            subView.frame = subFrame;
        }
    }
    
    // 3. 按钮基准改为 alertW（去除重复叠加的 safeInsets）
    if (_cancelBtn || _doneBtn) {
        CGFloat halfAlertW = alertW * 0.5f;
        if (_cancelBtn) {
            CGRect cancelBtnFrame = self.pickerStyle.cancelBtnFrame;
            if (cancelBtnFrame.origin.x >= halfAlertW) {
                cancelBtnFrame.origin.x = alertW - cancelBtnFrame.size.width - self.cancelBtnMargin;
            }
            self.cancelBtn.frame = cancelBtnFrame;
        }
        if (_doneBtn) {
            CGRect doneBtnFrame = self.pickerStyle.doneBtnFrame;
            if (doneBtnFrame.origin.x >= halfAlertW) {
                doneBtnFrame.origin.x = alertW - doneBtnFrame.size.width - self.doneBtnMargin;
            }
            self.doneBtn.frame = doneBtnFrame;
        }
    }

    // 4. 标题居中
    if (self.titleLabel) {
        CGFloat leftMargin = _cancelBtn ? CGRectGetMaxX(_cancelBtn.frame) + 8.0f : 16.0f;
        CGFloat rightMargin = _doneBtn ? (alertW - CGRectGetMinX(_doneBtn.frame)) + 8.0f : 16.0f;
        CGRect titleFrame = self.titleLabel.frame;
        titleFrame.origin.x = leftMargin;
        titleFrame.size.width = MAX(alertW - leftMargin - rightMargin, 0.0f);
        self.titleLabel.frame = titleFrame;
    }

    // 5. 刷新顶部圆角
    if (self.pickerStyle.topCornerRadius > 0) {
        [BRPickerStyle br_setView:_alertView
                  roundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight
                       withRadius:self.pickerStyle.topCornerRadius];
    }
}



#pragma mark - 蒙层视图
- (UIView *)maskBgView {
    if (!_maskBgView) {
        _maskBgView = [[UIView alloc]initWithFrame:self.keyView.bounds];
        _maskBgView.backgroundColor = self.pickerStyle.maskColor;
        // 设置子视图的大小随着父视图变化
        _maskBgView.autoresizingMask = UIViewAutoresizingFlexibleBottomMargin | UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        _maskBgView.userInteractionEnabled = YES;
        UITapGestureRecognizer *myTap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(didTapMaskBgView:)];
        [_maskBgView addGestureRecognizer:myTap];
    }
    return _maskBgView;
}

#pragma mark - 弹框视图
- (UIView *)alertView {
    if (!_alertView) {
        CGFloat accessoryViewHeight = 0;
        if (self.pickerHeaderView) {
            accessoryViewHeight += self.pickerHeaderView.bounds.size.height;
        }
        if (self.pickerFooterView) {
            accessoryViewHeight += self.pickerFooterView.bounds.size.height;
        }
        CGFloat height = self.pickerStyle.titleBarHeight + self.pickerStyle.pickerHeight + self.pickerStyle.paddingBottom + accessoryViewHeight;
        _alertView = [[UIView alloc]initWithFrame:CGRectMake(0, self.keyView.bounds.size.height - height, self.keyView.bounds.size.width, height)];
        _alertView.backgroundColor = self.pickerStyle.alertViewColor ? self.pickerStyle.alertViewColor : self.pickerStyle.pickerColor;
        if (!self.pickerStyle.topCornerRadius && !self.pickerStyle.hiddenShadowLine) {
            // 设置弹框视图顶部边框线
            UIView *shadowLineView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _alertView.frame.size.width, self.pickerStyle.shadowLineHeight)];
            shadowLineView.backgroundColor = self.pickerStyle.shadowLineColor;
            shadowLineView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
            [_alertView addSubview:shadowLineView];
        }
        _alertView.autoresizingMask = UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleWidth;
    }
    return _alertView;
}

#pragma mark - 标题栏视图
- (UIView *)titleBarView {
    if (!_titleBarView) {
        _titleBarView =[[UIView alloc]initWithFrame:CGRectMake(0, 0, self.keyView.bounds.size.width, self.pickerStyle.titleBarHeight)];
        _titleBarView.backgroundColor = self.pickerStyle.titleBarColor;
        _titleBarView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        if (!self.pickerStyle.hiddenTitleLine) {
            // 设置标题栏底部分割线
            UIView *titleLineView = [[UIView alloc]initWithFrame:CGRectMake(0, _titleBarView.frame.size.height - 0.5f, _titleBarView.frame.size.width, 0.5f)];
            titleLineView.backgroundColor = self.pickerStyle.titleLineColor;
            titleLineView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
            [_titleBarView addSubview:titleLineView];
        }
    }
    return _titleBarView;
}

#pragma mark - 取消按钮
- (UIButton *)cancelBtn {
    if (!_cancelBtn) {
        _cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _cancelBtn.frame = self.pickerStyle.cancelBtnFrame;
        _cancelBtn.autoresizingMask = UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleLeftMargin;
        _cancelBtn.backgroundColor = self.pickerStyle.cancelColor;;
        _cancelBtn.titleLabel.font = self.pickerStyle.cancelTextFont;
        [_cancelBtn setTitleColor:self.pickerStyle.cancelTextColor forState:UIControlStateNormal];
        if (self.pickerStyle.cancelBtnImage) {
            [_cancelBtn setImage:self.pickerStyle.cancelBtnImage forState:UIControlStateNormal];
        }
        if (self.pickerStyle.cancelBtnTitle) {
            [_cancelBtn setTitle:self.pickerStyle.cancelBtnTitle forState:UIControlStateNormal];
        }
        [_cancelBtn addTarget:self action:@selector(clickCancelBtn) forControlEvents:UIControlEventTouchUpInside];
        // 设置按钮圆角或边框
        if (self.pickerStyle.cancelBorderStyle == BRBorderStyleSolid) {
            _cancelBtn.layer.cornerRadius = self.pickerStyle.cancelCornerRadius > 0 ? self.pickerStyle.cancelCornerRadius : 6.0f;
            _cancelBtn.layer.borderColor = self.pickerStyle.cancelTextColor.CGColor;
            _cancelBtn.layer.borderWidth = self.pickerStyle.cancelBorderWidth > 0 ? self.pickerStyle.cancelBorderWidth : 1.0f;
            _cancelBtn.layer.masksToBounds = YES;
        } else if (self.pickerStyle.cancelBorderStyle == BRBorderStyleFill) {
            _cancelBtn.layer.cornerRadius = self.pickerStyle.cancelCornerRadius > 0 ? self.pickerStyle.cancelCornerRadius : 6.0f;
            _cancelBtn.layer.masksToBounds = YES;
        }
    }
    return _cancelBtn;
}

#pragma mark - 确定按钮
- (UIButton *)doneBtn {
    if (!_doneBtn) {
        _doneBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _doneBtn.frame = self.pickerStyle.doneBtnFrame;
        _doneBtn.autoresizingMask = UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleLeftMargin;
        _doneBtn.backgroundColor = self.pickerStyle.doneColor;
        if (self.pickerStyle.doneBtnImage) {
            [_doneBtn setImage:self.pickerStyle.doneBtnImage forState:UIControlStateNormal];
        }
        if (self.pickerStyle.doneBtnTitle) {
            _doneBtn.titleLabel.font = self.pickerStyle.doneTextFont;
            [_doneBtn setTitleColor:self.pickerStyle.doneTextColor forState:UIControlStateNormal];
            [_doneBtn setTitle:self.pickerStyle.doneBtnTitle forState:UIControlStateNormal];
        }
        [_doneBtn addTarget:self action:@selector(clickDoneBtn) forControlEvents:UIControlEventTouchUpInside];
        // 设置按钮圆角或边框
        if (self.pickerStyle.doneBorderStyle == BRBorderStyleSolid) {
            _doneBtn.layer.cornerRadius = self.pickerStyle.doneCornerRadius > 0 ? self.pickerStyle.doneCornerRadius : 6.0f;
            _doneBtn.layer.borderColor = self.pickerStyle.doneTextColor.CGColor;
            _doneBtn.layer.borderWidth = self.pickerStyle.doneBorderWidth > 0 ? self.pickerStyle.doneBorderWidth : 1.0f;
            _doneBtn.layer.masksToBounds = YES;
        } else if (self.pickerStyle.doneBorderStyle == BRBorderStyleFill) {
            _doneBtn.layer.cornerRadius = self.pickerStyle.doneCornerRadius > 0 ? self.pickerStyle.doneCornerRadius : 6.0f;
            _doneBtn.layer.masksToBounds = YES;
        }
    }
    return _doneBtn;
}

#pragma mark - 中间标题label
- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc]initWithFrame:self.pickerStyle.titleLabelFrame];
        _titleLabel.backgroundColor = self.pickerStyle.titleLabelColor;
        _titleLabel.autoresizingMask = UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleLeftMargin;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.font = self.pickerStyle.titleTextFont;
        _titleLabel.textColor = self.pickerStyle.titleTextColor;
        _titleLabel.text = self.title;
    }
    return _titleLabel;
}

#pragma mark - 点击蒙层视图事件
- (void)didTapMaskBgView:(UITapGestureRecognizer *)sender {
    [self removePickerFromView:nil];
    if (self.cancelBlock) {
        self.cancelBlock();
    }
}

#pragma mark - 取消按钮的点击事件
- (void)clickCancelBtn {
    if (self.cancelBlock) {
        self.cancelBlock();
    }
    [self removePickerFromView:nil];
}

#pragma mark - 确定按钮的点击事件
- (void)clickDoneBtn {
    if (self.doneBlock) {
        self.doneBlock();
    }
    [self removePickerFromView:nil];
}

#pragma mark - 添加视图方法
- (void)addPickerToView:(UIView *)view {
    if (view) {
        self.frame = view.bounds;
        self.autoresizingMask = UIViewAutoresizingFlexibleBottomMargin | UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        
        CGFloat accessoryViewHeight = 0;
        if (self.pickerHeaderView) {
            CGRect rect = self.pickerHeaderView.frame;
            self.pickerHeaderView.frame = CGRectMake(0, 0, view.bounds.size.width, rect.size.height);
            self.pickerHeaderView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
            [self addSubview:self.pickerHeaderView];
            
            accessoryViewHeight += self.pickerHeaderView.bounds.size.height;
        }
        if (self.pickerFooterView) {
            CGRect rect = self.pickerFooterView.frame;
            self.pickerFooterView.frame = CGRectMake(0, view.bounds.size.height - rect.size.height, view.bounds.size.width, rect.size.height);
            self.pickerFooterView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
            [self addSubview:self.pickerFooterView];
            
            accessoryViewHeight += self.pickerFooterView.bounds.size.height;
        }
        
        [view addSubview:self];
    } else {
        [self initUI];
        [self.keyView addSubview:self];
        self.frame = self.keyView.bounds;
        self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

        CGFloat accessoryViewHeight = 0;
        if (self.pickerHeaderView) {
            accessoryViewHeight += self.pickerHeaderView.bounds.size.height;
        }
        if (self.pickerFooterView) {
            accessoryViewHeight += self.pickerFooterView.bounds.size.height;
        }
        CGFloat height = self.pickerStyle.titleBarHeight + self.pickerStyle.pickerHeight + self.pickerStyle.paddingBottom + accessoryViewHeight;

        // 1. 先按 375 居中算出目标 frame，确保后续 header/footer 和子控件拿到的是 375 宽度
        CGRect targetFrame = [self br_targetAlertFrameWithHeight:height];

        if (self.pickerHeaderView) {
            CGRect rect = self.pickerHeaderView.frame;
            CGFloat titleBarHeight = self.pickerStyle.hiddenTitleBarView ? 0 : self.pickerStyle.titleBarHeight;
            self.pickerHeaderView.frame = CGRectMake(0, titleBarHeight, targetFrame.size.width, rect.size.height);
            self.pickerHeaderView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
            [self.alertView addSubview:self.pickerHeaderView];
        }
        if (self.pickerFooterView) {
            CGRect rect = self.pickerFooterView.frame;
            self.pickerFooterView.frame = CGRectMake(0, height - self.pickerStyle.paddingBottom - rect.size.height, targetFrame.size.width, rect.size.height);
            self.pickerFooterView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
            [self.alertView addSubview:self.pickerFooterView];
        }

        // 2. 动画前初始位置（保持居中后的 targetFrame.origin.x，仅 y 在屏幕底部外）
        CGRect startFrame = targetFrame;
        startFrame.origin.y = CGRectGetHeight(self.bounds);
        self.alertView.frame = startFrame;

        // 3. 弹出动画
        if (!self.pickerStyle.hiddenMaskView) {
            self.maskBgView.alpha = 0;
        }
        [UIView animateWithDuration:0.3f animations:^{
            if (!self.pickerStyle.hiddenMaskView) {
                self.maskBgView.alpha = 1;
            }
            self.alertView.frame = targetFrame;
        }];
    }

}
// 计算 alertView 最终显示状态的 frame（扣除左右安全区，iPad / Duo / 宽屏限制 375 居中）
- (CGRect)br_targetAlertFrameWithHeight:(CGFloat)height {
    CGFloat containerW = CGRectGetWidth(self.bounds);
    CGFloat containerH = CGRectGetHeight(self.bounds);
    if (containerW <= 0 || containerH <= 0) {
        containerW = CGRectGetWidth(self.keyView.bounds);
        containerH = CGRectGetHeight(self.keyView.bounds);
    }

    UIEdgeInsets safe = UIEdgeInsetsZero;
    if (@available(iOS 11.0, *)) {
        UIView *safeSource = self.window ?: (self.keyView ?: self);
        safe = safeSource.safeAreaInsets;
    }

    CGFloat safeAvailableW = MAX(containerW - safe.left - safe.right, 0.0f);
    BOOL isPad = (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad);
    BOOL isDuo = (isPad || safeAvailableW > 430.0f)
    ? MIN(375.0f, safeAvailableW)
    : safeAvailableW;

    // iPad、Duo 或横屏宽屏下固定最大 375，普通手机竖屏下铺满可用宽度
    CGFloat alertW = (isPad || isDuo || safeAvailableW > 430.0f)
                   ? MIN(375.0f, safeAvailableW)
                   : safeAvailableW;

    CGFloat alertX = safe.left + (safeAvailableW - alertW) * 0.5f;
    CGFloat alertY = containerH - height;
    return CGRectMake(alertX, alertY, alertW, height);
}

#pragma mark - 移除视图方法
- (void)removePickerFromView:(UIView *)view {
    if (view) {
        [self removeFromSuperview];
    } else {
        // 关闭动画
        [UIView animateWithDuration:0.2f animations:^{
            CGFloat alertViewHeight = self.alertView.bounds.size.height;
            CGRect rect = self.alertView.frame;
            rect.origin.y += alertViewHeight;
            self.alertView.frame = rect;
            if (!self.pickerStyle.hiddenMaskView) {
                self.maskBgView.alpha = 0;
            }
        } completion:^(BOOL finished) {
            [self removeFromSuperview];
        }];
    }
}

#pragma mark - 刷新选择器数据
- (void)reloadData {
    
}

#pragma mark - 添加自定义视图到选择器（picker）上
- (void)addSubViewToPicker:(UIView *)customView {
    
}

#pragma mark - 添加自定义视图到标题栏（titleBar）上
- (void)addSubViewToTitleBar:(UIView *)customView {
    if (!self.pickerStyle.hiddenTitleBarView) {
        [self.titleBarView addSubview:customView];
    }
}

- (BRPickerStyle *)pickerStyle {
    if (!_pickerStyle) {
        _pickerStyle = [[BRPickerStyle alloc]init];
    }
    return _pickerStyle;
}

- (UIView *)keyView {
    if (!_keyView) {
        _keyView = BRGetKeyWindow();
    }
    return _keyView;
}

#pragma mark - setter 方法（支持动态设置标题）
- (void)setTitle:(NSString *)title {
    _title = title;
    if (_titleLabel) {
        _titleLabel.text = title;
    }
}

- (void)dealloc {
    NSLog(@"%@ dealloc", NSStringFromClass([self class]));
}

@end
