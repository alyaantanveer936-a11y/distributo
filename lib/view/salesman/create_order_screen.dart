import 'package:flutter/material.dart';
import '../../core/theme/app_background.dart';
import '../../core/theme/app_colors.dart';
import '../../customWidgets/salesmanOrderScreenWidgets/order_information_card.dart';
import '../../customWidgets/salesmanOrderScreenWidgets/order_summary_card.dart';
import '../../customWidgets/salesmanOrderScreenWidgets/selected_product_card.dart';
import '../../customWidgets/salesmanOrderScreenWidgets/shop_selection_card.dart';
import '../../customWidgets/salesmanOrderScreenWidgets/product_selection_card.dart';
import '../../model/order_item_model.dart';
import '../../model/product_model.dart';
import '../../model/category_model.dart';
import '../../model/shop_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../viewmodel/shop_viewmodel.dart';
import '../../viewmodel/category_viewmodel.dart';
import '../../viewmodel/product_viewmodel.dart';
import '../../viewmodel/order_viewmodel.dart';
import '../../model/order_model.dart';
import '../../viewmodel/visit_viewmodel.dart';
import '../../model/visit_model.dart';
import '../../providers/auth_provider.dart';
import '../admin/shopManage/add_edit_shop_dialog.dart';
import 'dart:io';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

class CreateOrderScreen extends ConsumerStatefulWidget {
  final Order? existingOrder;

  const CreateOrderScreen({super.key, this.existingOrder});

  @override
  ConsumerState<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends ConsumerState<CreateOrderScreen> {

  String currentDate = DateFormat('dd MMM yyyy').format(DateTime.now());
  String currentTime = DateFormat('hh:mm a').format(DateTime.now());
  String currentLocation = "Awaiting Capture...";

  bool imageCaptured = false;
  bool isCapturing = false;
  String? shopImageUrl;
  double? latitude;
  double? longitude;

  Shop? selectedShop;

  Category? selectedCategory;
  Product? selectedProduct;

  int quantity = 1;
  List<OrderItem> selectedItems = [];

  @override
  void initState() {
    super.initState();
    if (widget.existingOrder != null) {
      imageCaptured = true;
      selectedItems = List.from(widget.existingOrder!.items);
      // Wait for provider to read the shop list
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final allShops = ref.read(shopProvider);
        try {
          setState(() {
            selectedShop = allShops.firstWhere((s) => s.id == widget.existingOrder!.shopId);
          });
        } catch (_) {}
      });
    }
  }

  Future<void> onCaptureImage() async {
    setState(() => isCapturing = true);
    try {
      // 1. Location
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception("Location permissions denied");
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception("Location permissions permanently denied");
      }
      
      Position position = await Geolocator.getCurrentPosition();
      latitude = position.latitude;
      longitude = position.longitude;

      // 2. Camera (Heavy compression to keep Base64 small)
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera, 
        imageQuality: 30,
        maxWidth: 400,
        maxHeight: 400,
      );
      if (image == null) {
        setState(() => isCapturing = false);
        return;
      }

      // 3. Base64 Encode instead of Upload
      final bytes = await File(image.path).readAsBytes();
      shopImageUrl = base64Encode(bytes);
      
      setState(() {
        imageCaptured = true;
        currentLocation = "Lat: ${latitude!.toStringAsFixed(4)}, Lng: ${longitude!.toStringAsFixed(4)}";
        isCapturing = false;
      });
      
    } catch (e) {
      setState(() => isCapturing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Capture Failed: $e')));
      }
    }
  }

  void onShopChanged(Shop? shop) {
    setState(() {
      selectedShop = shop;
    });
  }

  void requestNewShop() {
    // Pre-filling with salesman's dummy distribution ID and setting isPending true
    showAddEditShopDialog(context, ref, prefilledDistributionId: "dist1", isPending: true);
  }

  void onCategoryChanged(Category? category) {
    setState(() {
      selectedCategory = category;
      selectedProduct = null;
    });
  }

  void requestNewCategory() {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Request New Category"),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: "Category Name"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                final adminId = ref.read(currentAdminIdProvider) ?? '';
                final newCategory = Category(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  adminId: adminId,
                  name: nameController.text.trim(),
                  isPending: true,
                );
                ref.read(categoryProvider.notifier).addCategory(newCategory);
                setState(() {
                  selectedCategory = newCategory;
                  selectedProduct = null;
                });
                Navigator.pop(context);
              },
              child: const Text("Request & Use"),
            ),
          ],
        );
      },
    );
  }


  void onProductChanged(Product? product) {
    setState(() {
      selectedProduct = product;
    });
  }

  void requestNewProduct() {
    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a category first.")),
      );
      return;
    }

    final nameController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Request New Product"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Product Name"),
              ),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Product Price"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty || priceController.text.trim().isEmpty) return;
                
                final adminId = ref.read(currentAdminIdProvider) ?? '';
                final newProduct = Product(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  adminId: adminId,
                  categoryId: selectedCategory!.id,
                  name: nameController.text.trim(),
                  description: '',
                  price: double.tryParse(priceController.text.trim()) ?? 0.0,
                  isPending: true,
                );
                
                ref.read(productProvider.notifier).addProduct(newProduct);
                
                setState(() {
                  selectedProduct = newProduct;
                });
                
                Navigator.pop(context);
              },
              child: const Text("Request & Use"),
            ),
          ],
        );
      },
    );
  }

  void increaseQuantity() {
    setState(() {
      quantity++;
    });
  }

  void decreaseQuantity() {
    if (quantity > 1) {
      setState(() {
        quantity--;
      });
    }
  }

  void addProduct() {
    if (selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a product"),
        ),
      );
      return;
    }

    final index = selectedItems.indexWhere(
          (item) => item.productId == selectedProduct!.id,
    );

    if (index != -1) {
      selectedItems[index] = selectedItems[index].copyWith(
        quantity: selectedItems[index].quantity + quantity,
      );
    } else {
      selectedItems.add(
        OrderItem(
          productId: selectedProduct!.id,
          productName: selectedProduct!.name,
          quantity: quantity,
          unitPrice: selectedProduct!.price,
        ),
      );
    }

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${selectedProduct!.name} added successfully."),
      ),
    );
  }

  void increaseItem(OrderItem item) {

    final index =
    selectedItems.indexWhere(
            (e) => e.productId == item.productId);

    selectedItems[index] =
        selectedItems[index].copyWith(
          quantity:
          selectedItems[index].quantity + 1,
        );

    setState(() {});
  }
  void decreaseItem(OrderItem item) {

    final index =
    selectedItems.indexWhere(
            (e) => e.productId == item.productId);

    if (selectedItems[index].quantity == 1) {

      selectedItems.removeAt(index);

    } else {

      selectedItems[index] =
          selectedItems[index].copyWith(
            quantity:
            selectedItems[index].quantity - 1,
          );

    }

    setState(() {});
  }
  void removeItem(OrderItem item) {

    selectedItems.removeWhere(
            (e) => e.productId == item.productId);

    setState(() {});
  }
  int get totalProducts => selectedItems.length;

  int get totalQuantity =>
      selectedItems.fold(
        0,
            (sum, item) => sum + item.quantity,
      );

  double get totalAmount =>
      selectedItems.fold(
        0,
            (sum, item) => sum + item.total,
      );

  void placeOrder() {
    if (selectedShop == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a shop"),
        ),
      );
      return;
    }

    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please add at least one product"),
        ),
      );
      return;
    }

    if (!imageCaptured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please capture the shop image"),
        ),
      );
      return;
    }

    final adminId = ref.read(currentAdminIdProvider) ?? '';
    final newOrder = Order(
      id: widget.existingOrder?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      adminId: adminId,
      salesmanId: widget.existingOrder?.salesmanId ?? "salesman1",
      shopId: selectedShop!.id,
      orderDate: widget.existingOrder?.orderDate ?? DateTime.now(),
      items: selectedItems,
      totalAmount: totalAmount,
      status: widget.existingOrder?.status ?? 'Pending',
      shopImageUrl: shopImageUrl ?? widget.existingOrder?.shopImageUrl,
      latitude: latitude ?? widget.existingOrder?.latitude,
      longitude: longitude ?? widget.existingOrder?.longitude,
    );

    if (widget.existingOrder == null) {
      ref.read(orderProvider.notifier).addOrder(newOrder);

      // Record Visit
      final newVisit = Visit(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        adminId: adminId,
        salesmanId: widget.existingOrder?.salesmanId ?? "salesman1",
        shopId: selectedShop!.id,
        shopName: selectedShop!.shopName,
        shopImageUrl: shopImageUrl,
        visitDate: DateTime.now(),
        remarks: "Order created successfully for amount Rs.${totalAmount.toStringAsFixed(2)}",
        latitude: latitude ?? 0.0,
        longitude: longitude ?? 0.0,
        orderPlaced: true,
      );
      ref.read(visitProvider.notifier).addVisit(newVisit);

    } else {
      ref.read(orderProvider.notifier).updateOrder(newOrder);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Order is ready to submit"),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final shops = List<Shop>.from(ref.watch(shopProvider));
    
    // Inject selectedShop if missing
    if (selectedShop != null && !shops.contains(selectedShop)) {
      shops.add(selectedShop!);
    }

    final categories = List<Category>.from(ref.watch(categoryProvider));
    
    // Inject selectedCategory if it's missing (to prevent a brief red flash while waiting for Firestore sync)
    if (selectedCategory != null && !categories.contains(selectedCategory)) {
      categories.add(selectedCategory!);
    }

    final allProducts = ref.watch(productProvider);

    final filteredProducts = selectedCategory == null
        ? <Product>[]
        : allProducts.where(
          (product) =>
      product.categoryId == selectedCategory!.id,
    ).toList();
    
    // Inject selectedProduct if it's missing
    if (selectedProduct != null && !filteredProducts.contains(selectedProduct)) {
      filteredProducts.add(selectedProduct!);
    }


    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        appBar: AppBar(
          title: Text(widget.existingOrder == null ? "Create Order" : "Edit Order"),
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),

            child: Column(
              children: [

                OrderInformationCard(
                  date: currentDate,
                  time: currentTime,
                  location: currentLocation,
                  imageCaptured: imageCaptured,
                  onCaptureImage: isCapturing ? () {} : onCaptureImage,
                ),

                const SizedBox(height: 16),

                ShopSelectionCard(
                  shops: shops,
                  selectedShop: selectedShop,
                  onShopChanged: onShopChanged,
                  onRequestNewShop: requestNewShop,
                ),

                const SizedBox(height: 16),

                ProductSelectionCard(
                  categories: categories,
                  selectedCategory: selectedCategory,
                  onCategoryChanged: onCategoryChanged,

                  products: filteredProducts,

                  selectedProduct: selectedProduct,
                  onProductChanged: onProductChanged,

                  quantity: quantity,
                  onIncrease: increaseQuantity,
                  onDecrease: decreaseQuantity,

                  onAddProduct: addProduct,
                  onRequestNewCategory: requestNewCategory,
                  onRequestNewProduct: requestNewProduct,
                ),
                const SizedBox(height: 16),

                SelectedProductsCard(
                  items: selectedItems,
                  onIncrease: increaseItem,
                  onDecrease: decreaseItem,
                  onRemove: removeItem,
                ),
                const SizedBox(height: 16),

                OrderSummaryCard(
                  totalProducts: totalProducts,
                  totalQuantity: totalQuantity,
                  totalAmount: totalAmount,

                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: placeOrder,
                    icon: const Icon(Icons.shopping_cart_checkout),
                    label: Text(
                      widget.existingOrder == null ? "Place Order" : "Update Order",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}