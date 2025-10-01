//
//  Order Extractor JavaScript
//  平台订单数据提取脚本
//
//  Created by Assistant on 2025-09-18.
//

(function() {
    'use strict';
    
    // 全局对象
    window.OrderExtractor = {
        
        // 检测当前平台
        detectPlatform: function() {
            const hostname = window.location.hostname.toLowerCase();
            const url = window.location.href.toLowerCase();
            
            if (hostname.includes('taobao.com') || hostname.includes('tmall.com')) {
                return 'taobao';
            } else if (hostname.includes('jd.com')) {
                return 'jd';
            } else if (hostname.includes('pinduoduo.com') || hostname.includes('yangkeduo.com')) {
                return 'pdd';
            } else if (hostname.includes('suning.com')) {
                return 'suning';
            } else if (hostname.includes('kaola.com')) {
                return 'kaola';
            }
            return 'unknown';
        },
        
        // 检测页面类型
        detectPageType: function() {
            const url = window.location.href.toLowerCase();
            
            if (url.includes('order') || url.includes('trade')) {
                if (url.includes('list') || url.includes('all')) {
                    return 'order_list';
                } else if (url.includes('detail')) {
                    return 'order_detail';
                }
                return 'order_list';
            }
            
            if (url.includes('item') || url.includes('product')) {
                return 'product';
            }
            
            if (url.includes('login') || url.includes('signin') || url.includes('auth')) {
                return 'login';
            }
            
            return 'unknown';
        },
        
        // 主提取函数
        extractOrders: function() {
            try {
                const platform = this.detectPlatform();
                const pageType = this.detectPageType();
                
                console.log('Detected platform:', platform);
                console.log('Detected page type:', pageType);
                
                // 增强平台检测
                if (platform === 'unknown') {
                    return { 
                        error: 'Unsupported platform',
                        details: {
                            hostname: window.location.hostname,
                            url: window.location.href,
                            suggestions: ['请确保在支持的电商平台页面（淘宝、天猫、京东、拼多多等）']
                        }
                    };
                }
                
                // 增强页面类型检测
                if (pageType !== 'order_list' && pageType !== 'order_detail') {
                    return { 
                        error: 'Not an order page',
                        details: {
                            detectedPageType: pageType,
                            currentUrl: window.location.href,
                            suggestions: ['请导航到订单列表页面或订单详情页面']
                        }
                    };
                }
                
                let rawResult;
                switch (platform) {
                    case 'taobao':
                    case 'tmall':
                        rawResult = this.extractTaobaoOrders();
                        break;
                    case 'jd':
                        rawResult = this.extractJDOrders();
                        break;
                    case 'pdd':
                        rawResult = this.extractPDDOrders();
                        break;
                    case 'suning':
                        rawResult = this.extractSuningOrders();
                        break;
                    case 'kaola':
                        rawResult = this.extractKaolaOrders();
                        break;
                    default:
                        return { error: 'Platform not supported' };
                }
                
                // 使用新的验证逻辑
                return this.validateExtractionResult(rawResult, platform);
                
            } catch (error) {
                console.error('Extraction error:', error);
                return { 
                    error: 'Extraction failed',
                    details: {
                        message: error.message,
                        stack: error.stack,
                        platform: platform,
                        pageType: pageType,
                        suggestions: [
                            '请刷新页面后重试',
                            '检查网络连接',
                            '确保页面完全加载'
                        ]
                    }
                };
            }
        },
        
        // 淘宝/天猫订单提取
        extractTaobaoOrders: function() {
            const orders = [];
            
            // 订单列表页面
            const orderElements = document.querySelectorAll('.order-item, .trade-order, .order-wrapper');
            
            orderElements.forEach(function(orderEl, index) {
                try {
                    const order = {
                        id: 'taobao_' + Date.now() + '_' + index,
                        platform: 'taobao',
                        orderNumber: '',
                        orderDate: new Date().toISOString(),
                        orderStatus: 'unknown',
                        totalAmount: 0,
                        shopName: '',
                        items: [],
                        shippingInfo: null,
                        paymentInfo: null,
                        createdAt: new Date().toISOString(),
                        updatedAt: new Date().toISOString()
                    };
                    
                    // 提取订单号
                    const orderNumberEl = orderEl.querySelector('.order-number, .order-no, .trade-no, [data-order-number]');
                    if (orderNumberEl) {
                        order.orderNumber = orderNumberEl.textContent.trim();
                    }
                    
                    // 提取店铺名称
                    const shopNameEl = orderEl.querySelector('.shop-name, .store-name, .seller-name, .shop-title');
                    if (shopNameEl) {
                        order.shopName = shopNameEl.textContent.trim();
                    }
                    
                    // 提取订单状态
                    const statusEl = orderEl.querySelector('.order-status, .trade-status, .status');
                    if (statusEl) {
                        const statusText = statusEl.textContent.trim().toLowerCase();
                        order.orderStatus = this.mapOrderStatus(statusText);
                    }
                    
                    // 提取总金额
                    const amountEl = orderEl.querySelector('.order-total, .total-amount, .order-price, .amount-payable');
                    if (amountEl) {
                        const amountText = amountEl.textContent.replace(/[^0-9.]/g, '');
                        order.totalAmount = parseFloat(amountText) || 0;
                    }
                    
                    // 提取商品信息
                    const itemElements = orderEl.querySelectorAll('.item, .product, .goods, .order-item-info');
                    itemElements.forEach(function(itemEl, itemIndex) {
                        const item = {
                            id: 'item_' + Date.now() + '_' + itemIndex,
                            name: '',
                            quantity: 1,
                            price: 0,
                            totalPrice: 0,
                            skuId: '',
                            imageUrl: '',
                            category: ''
                        };
                        
                        // 商品名称
                        const nameEl = itemEl.querySelector('.item-name, .product-name, .goods-name, .title, .name');
                        if (nameEl) {
                            item.name = nameEl.textContent.trim();
                        }
                        
                        // 商品价格
                        const priceEl = itemEl.querySelector('.item-price, .product-price, .goods-price, .price');
                        if (priceEl) {
                            const priceText = priceEl.textContent.replace(/[^0-9.]/g, '');
                            item.price = parseFloat(priceText) || 0;
                        }
                        
                        // 商品数量
                        const quantityEl = itemEl.querySelector('.item-quantity, .product-quantity, .quantity, .num');
                        if (quantityEl) {
                            const quantityText = quantityEl.textContent.replace(/[^0-9]/g, '');
                            item.quantity = parseInt(quantityText) || 1;
                        }
                        
                        // 商品图片
                        const imageEl = itemEl.querySelector('img');
                        if (imageEl) {
                            item.imageUrl = imageEl.src || imageEl.dataset.src;
                        }
                        
                        item.totalPrice = item.price * item.quantity;
                        order.items.push(item);
                    });
                    
                    // 只有有订单号和商品时才添加
                    if (order.orderNumber && order.items.length > 0) {
                        orders.push(order);
                    }
                } catch (error) {
                    console.error('Error processing order:', error);
                }
            });
            
            return orders.length > 0 ? orders : { error: 'No orders found' };
        },
        
        // 京东订单提取
        extractJDOrders: function() {
            const orders = [];
            
            const orderElements = document.querySelectorAll('.order-item, .order-list-item, .order-wrapper');
            
            orderElements.forEach(function(orderEl, index) {
                try {
                    const order = {
                        id: 'jd_' + Date.now() + '_' + index,
                        platform: 'jd',
                        orderNumber: '',
                        orderDate: new Date().toISOString(),
                        orderStatus: 'unknown',
                        totalAmount: 0,
                        shopName: '',
                        items: [],
                        shippingInfo: null,
                        paymentInfo: null,
                        createdAt: new Date().toISOString(),
                        updatedAt: new Date().toISOString()
                    };
                    
                    // 提取订单号
                    const orderNumberEl = orderEl.querySelector('.order-number, .order-no, .order-id');
                    if (orderNumberEl) {
                        order.orderNumber = orderNumberEl.textContent.trim();
                    }
                    
                    // 提取店铺名称
                    const shopNameEl = orderEl.querySelector('.shop-name, .store-name, .seller-name');
                    if (shopNameEl) {
                        order.shopName = shopNameEl.textContent.trim();
                    }
                    
                    // 提取总金额
                    const amountEl = orderEl.querySelector('.order-amount, .total-amount, .order-price');
                    if (amountEl) {
                        const amountText = amountEl.textContent.replace(/[^0-9.]/g, '');
                        order.totalAmount = parseFloat(amountText) || 0;
                    }
                    
                    // 提取商品信息
                    const itemElements = orderEl.querySelectorAll('.product-item, .goods-item, .item');
                    itemElements.forEach(function(itemEl, itemIndex) {
                        const item = {
                            id: 'item_' + Date.now() + '_' + itemIndex,
                            name: '',
                            quantity: 1,
                            price: 0,
                            totalPrice: 0,
                            skuId: '',
                            imageUrl: '',
                            category: ''
                        };
                        
                        const nameEl = itemEl.querySelector('.product-name, .goods-name, .item-name');
                        if (nameEl) {
                            item.name = nameEl.textContent.trim();
                        }
                        
                        const priceEl = itemEl.querySelector('.product-price, .goods-price, .item-price');
                        if (priceEl) {
                            const priceText = priceEl.textContent.replace(/[^0-9.]/g, '');
                            item.price = parseFloat(priceText) || 0;
                        }
                        
                        item.totalPrice = item.price * item.quantity;
                        order.items.push(item);
                    });
                    
                    if (order.orderNumber && order.items.length > 0) {
                        orders.push(order);
                    }
                } catch (error) {
                    console.error('Error processing JD order:', error);
                }
            });
            
            return orders.length > 0 ? orders : { error: 'No JD orders found' };
        },
        
        // 拼多多订单提取
        extractPDDOrders: function() {
            const orders = [];
            
            const orderElements = document.querySelectorAll('.order-list-item, .order-item, .order-container');
            
            orderElements.forEach(function(orderEl, index) {
                try {
                    const order = {
                        id: 'pdd_' + Date.now() + '_' + index,
                        platform: 'pdd',
                        orderNumber: '',
                        orderDate: new Date().toISOString(),
                        orderStatus: 'unknown',
                        totalAmount: 0,
                        shopName: '',
                        items: [],
                        shippingInfo: null,
                        paymentInfo: null,
                        createdAt: new Date().toISOString(),
                        updatedAt: new Date().toISOString()
                    };
                    
                    // 提取订单号
                    const orderNumberEl = orderEl.querySelector('.order-sn, .order-number, .order-id');
                    if (orderNumberEl) {
                        order.orderNumber = orderNumberEl.textContent.trim();
                    }
                    
                    // 提取店铺名称
                    const shopNameEl = orderEl.querySelector('.store-name, .shop-name, .merchant-name');
                    if (shopNameEl) {
                        order.shopName = shopNameEl.textContent.trim();
                    }
                    
                    // 提取总金额
                    const amountEl = orderEl.querySelector('.order-price, .total-amount, .amount');
                    if (amountEl) {
                        const amountText = amountEl.textContent.replace(/[^0-9.]/g, '');
                        order.totalAmount = parseFloat(amountText) || 0;
                    }
                    
                    // 提取商品信息
                    const itemElements = orderEl.querySelectorAll('.goods-item, .product-item, .item');
                    itemElements.forEach(function(itemEl, itemIndex) {
                        const item = {
                            id: 'item_' + Date.now() + '_' + itemIndex,
                            name: '',
                            quantity: 1,
                            price: 0,
                            totalPrice: 0,
                            skuId: '',
                            imageUrl: '',
                            category: ''
                        };
                        
                        const nameEl = itemEl.querySelector('.goods-name, .product-name, .item-name');
                        if (nameEl) {
                            item.name = nameEl.textContent.trim();
                        }
                        
                        const priceEl = itemEl.querySelector('.goods-price, .product-price, .item-price');
                        if (priceEl) {
                            const priceText = priceEl.textContent.replace(/[^0-9.]/g, '');
                            item.price = parseFloat(priceText) || 0;
                        }
                        
                        item.totalPrice = item.price * item.quantity;
                        order.items.push(item);
                    });
                    
                    if (order.orderNumber && order.items.length > 0) {
                        orders.push(order);
                    }
                } catch (error) {
                    console.error('Error processing PDD order:', error);
                }
            });
            
            return orders.length > 0 ? orders : { error: 'No PDD orders found' };
        },
        
        // 苏宁订单提取
        extractSuningOrders: function() {
            // 暂时使用淘宝的提取逻辑作为基础
            return this.extractTaobaoOrders();
        },
        
        // 考拉订单提取
        extractKaolaOrders: function() {
            // 暂时使用淘宝的提取逻辑作为基础
            return this.extractTaobaoOrders();
        },
        
        // 订单状态映射
        mapOrderStatus: function(statusText) {
            const statusMap = {
                '待付款': 'pending',
                '待发货': 'paid',
                '待收货': 'shipped',
                '已送达': 'delivered',
                '已完成': 'completed',
                '已取消': 'cancelled',
                '已退款': 'refunded',
                'pending': 'pending',
                'paid': 'paid',
                'shipped': 'shipped',
                'delivered': 'delivered',
                'completed': 'completed',
                'cancelled': 'cancelled',
                'refunded': 'refunded'
            };
            
            // 标准化状态文本
            const normalizedStatus = statusText.toLowerCase();
            
            for (const [key, value] of Object.entries(statusMap)) {
                if (normalizedStatus.includes(key.toLowerCase())) {
                    return value;
                }
            }
            
            return 'unknown';
        },
        
        // 获取页面HTML内容用于调试
        getPageInfo: function() {
            return {
                url: window.location.href,
                title: document.title,
                platform: this.detectPlatform(),
                pageType: this.detectPageType(),
                hasOrders: document.querySelectorAll('.order-item, .order-list-item, .trade-order').length > 0,
                detectedElements: this.getDetectedElements()
            };
        },
        
        // 获取检测到的元素
        getDetectedElements: function() {
            const elements = [];
            const selectors = [
                '.order-item', '.trade-order', '.order-list-item',
                '.order-number', '.order-no', '.order-id',
                '.shop-name', '.store-name', '.seller-name',
                '.item-name', '.product-name', '.goods-name',
                '.item-price', '.product-price', '.goods-price',
                '.order-total', '.total-amount', '.order-price'
            ];
            
            selectors.forEach(function(selector) {
                const found = document.querySelectorAll(selector);
                if (found.length > 0) {
                    elements.push({
                        selector: selector,
                        count: found.length
                    });
                }
            });
            
            return elements;
        },
        
        // 验证提取结果
        validateExtractionResult: function(result, platform) {
            if (!result) {
                return { 
                    error: 'No extraction result',
                    details: { platform: platform }
                };
            }
            
            // 如果结果已经是错误对象，直接返回
            if (result.error) {
                return result;
            }
            
            // 验证订单数组
            if (!Array.isArray(result)) {
                return { 
                    error: 'Invalid result format',
                    details: { 
                        platform: platform,
                        resultType: typeof result
                    }
                };
            }
            
            if (result.length === 0) {
                return { 
                    error: 'No orders found',
                    details: {
                        platform: platform,
                        suggestions: [
                            '请确保页面已完全加载',
                            '检查是否有订单数据',
                            '尝试刷新页面后重新提取'
                        ]
                    }
                };
            }
            
            // 清理和验证每个订单
            const validatedOrders = [];
            const errors = [];
            
            result.forEach((order, index) => {
                try {
                    const validatedOrder = this.validateAndCleanOrder(order, index);
                    if (validatedOrder) {
                        validatedOrders.push(validatedOrder);
                    }
                } catch (error) {
                    errors.push({
                        orderIndex: index,
                        error: error.message
                    });
                }
            });
            
            // 返回验证结果
            const extractionResult = {
                success: true,
                platform: platform,
                totalFound: result.length,
                validOrders: validatedOrders.length,
                orders: validatedOrders,
                extractedAt: new Date().toISOString()
            };
            
            if (errors.length > 0) {
                extractionResult.warnings = errors;
            }
            
            return extractionResult;
        },
        
        // 验证和清理单个订单数据
        validateAndCleanOrder: function(order, index) {
            if (!order || typeof order !== 'object') {
                throw new Error('Invalid order object');
            }
            
            // 清理订单号
            const orderNumber = this.cleanText(order.orderNumber);
            if (!orderNumber) {
                throw new Error('Missing order number');
            }
            
            // 清理店铺名称
            const shopName = this.cleanText(order.shopName) || '未知店铺';
            
            // 验证和清理金额
            let totalAmount = 0;
            if (order.totalAmount && !isNaN(order.totalAmount)) {
                totalAmount = Math.round(parseFloat(order.totalAmount) * 100) / 100;
            }
            
            // 验证和清理商品列表
            const validItems = [];
            if (Array.isArray(order.items)) {
                order.items.forEach((item, itemIndex) => {
                    try {
                        const validItem = this.validateAndCleanItem(item, itemIndex);
                        if (validItem) {
                            validItems.push(validItem);
                        }
                    } catch (error) {
                        console.warn(`Item ${itemIndex} validation failed:`, error.message);
                    }
                });
            }
            
            if (validItems.length === 0) {
                throw new Error('No valid items found');
            }
            
            // 重新计算总金额（如果没有或不准确）
            if (totalAmount === 0) {
                totalAmount = validItems.reduce((sum, item) => sum + item.totalPrice, 0);
                totalAmount = Math.round(totalAmount * 100) / 100;
            }
            
            return {
                id: order.id || `${order.platform}_${Date.now()}_${index}`,
                platform: order.platform,
                orderNumber: orderNumber,
                orderDate: order.orderDate || new Date().toISOString(),
                orderStatus: this.validateOrderStatus(order.orderStatus),
                totalAmount: totalAmount,
                shopName: shopName,
                items: validItems,
                shippingInfo: order.shippingInfo || null,
                paymentInfo: order.paymentInfo || null,
                createdAt: order.createdAt || new Date().toISOString(),
                updatedAt: new Date().toISOString()
            };
        },
        
        // 验证和清理商品数据
        validateAndCleanItem: function(item, index) {
            if (!item || typeof item !== 'object') {
                throw new Error('Invalid item object');
            }
            
            const name = this.cleanText(item.name);
            if (!name) {
                throw new Error('Missing item name');
            }
            
            let price = 0;
            if (item.price && !isNaN(item.price)) {
                price = Math.round(parseFloat(item.price) * 100) / 100;
            }
            
            let quantity = 1;
            if (item.quantity && !isNaN(item.quantity) && item.quantity > 0) {
                quantity = parseInt(item.quantity);
            }
            
            const totalPrice = Math.round(price * quantity * 100) / 100;
            
            return {
                id: item.id || `item_${Date.now()}_${index}`,
                name: name,
                quantity: quantity,
                price: price,
                totalPrice: totalPrice,
                skuId: this.cleanText(item.skuId) || '',
                imageUrl: this.cleanUrl(item.imageUrl) || '',
                category: this.cleanText(item.category) || ''
            };
        },
        
        // 验证订单状态
        validateOrderStatus: function(status) {
            const validStatuses = ['pending', 'paid', 'shipped', 'delivered', 'completed', 'cancelled', 'refunded'];
            if (validStatuses.includes(status)) {
                return status;
            }
            return 'unknown';
        },
        
        // 清理文本
        cleanText: function(text) {
            if (!text || typeof text !== 'string') {
                return '';
            }
            return text.trim().replace(/\s+/g, ' ').replace(/[\r\n\t]/g, '');
        },
        
        // 清理URL
        cleanUrl: function(url) {
            if (!url || typeof url !== 'string') {
                return '';
            }
            
            const cleanedUrl = url.trim();
            
            // 验证URL格式
            try {
                new URL(cleanedUrl);
                return cleanedUrl;
            } catch (error) {
                // 如果不是完整URL，尝试补全
                if (cleanedUrl.startsWith('//')) {
                    return 'https:' + cleanedUrl;
                } else if (cleanedUrl.startsWith('/')) {
                    return window.location.origin + cleanedUrl;
                }
                return '';
            }
        }
    };
    
    // 返回提取结果
    return window.OrderExtractor.extractOrders();
})();