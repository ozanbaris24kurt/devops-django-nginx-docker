from django.shortcuts import render, get_object_or_404
from django.db.models import Q
from .models import Post

def index(request):
    q = request.GET.get('q', '').strip()
    posts = Post.objects.filter(published=True)
    if q:
        posts = posts.filter(Q(title__icontains=q) | Q(body__icontains=q))
    posts = posts.order_by('-created_at')
    return render(request, 'index.html', {'posts': posts, 'q': q})

def post_detail(request, slug):
    post = get_object_or_404(Post, slug=slug, published=True)
    return render(request, 'post_detail.html', {'post': post})
